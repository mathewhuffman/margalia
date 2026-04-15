import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  GetObjectCommand,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import { ThoughtMediaType } from '@prisma/client';
import { randomUUID } from 'crypto';
import { CreateMediaUploadDto } from './dto/create-media-upload.dto';

@Injectable()
export class ThoughtMediaStorageService {
  private readonly endpoint: string;
  private readonly region: string;
  private readonly bucket: string;
  private readonly accessKeyId: string;
  private readonly secretAccessKey: string;
  private readonly publicBaseUrl: string;
  private readonly uploadUrlTtlSeconds: number;
  private readonly downloadUrlTtlSeconds: number;
  private readonly s3Client: S3Client | null;

  constructor(private readonly configService: ConfigService) {
    this.endpoint = this.configService.get<string>('storage.endpoint', '');
    this.region = this.configService.get<string>('storage.region', 'auto');
    this.bucket = this.configService.get<string>('storage.bucket', '');
    this.accessKeyId = this.configService.get<string>(
      'storage.accessKeyId',
      '',
    );
    this.secretAccessKey = this.configService.get<string>(
      'storage.secretAccessKey',
      '',
    );
    this.publicBaseUrl = this.configService.get<string>(
      'storage.publicBaseUrl',
      '',
    );
    this.uploadUrlTtlSeconds = this.configService.get<number>(
      'storage.uploadUrlTtlSeconds',
      900,
    );
    this.downloadUrlTtlSeconds = this.configService.get<number>(
      'storage.downloadUrlTtlSeconds',
      3600,
    );

    this.s3Client = this.isConfigured
      ? new S3Client({
          region: this.region,
          endpoint: this.endpoint,
          forcePathStyle: true,
          credentials: {
            accessKeyId: this.accessKeyId,
            secretAccessKey: this.secretAccessKey,
          },
        })
      : null;
  }

  get isConfigured() {
    return (
      this.endpoint.length > 0 &&
      this.bucket.length > 0 &&
      this.accessKeyId.length > 0 &&
      this.secretAccessKey.length > 0
    );
  }

  async createUploadInstruction(userId: string, dto: CreateMediaUploadDto) {
    this.ensureConfigured();
    this.validateContentType(dto.mediaType, dto.contentType);

    const storageKey = this.buildStorageKey(userId, dto.fileName);
    const putCommand = new PutObjectCommand({
      Bucket: this.bucket,
      Key: storageKey,
      ContentType: dto.contentType,
    });

    const uploadUrl = await getSignedUrl(this.s3Client!, putCommand, {
      expiresIn: this.uploadUrlTtlSeconds,
    });

    return {
      provider: 'S3',
      method: 'PUT',
      storageKey,
      uploadUrl,
      headers: {
        'Content-Type': dto.contentType,
      },
      expiresAt: new Date(
        Date.now() + this.uploadUrlTtlSeconds * 1000,
      ).toISOString(),
    };
  }

  async resolveReadUrl(storageKey: string) {
    if (this.publicBaseUrl.length > 0) {
      const normalizedBase = this.publicBaseUrl.endsWith('/')
        ? this.publicBaseUrl
        : `${this.publicBaseUrl}/`;
      return new URL(storageKey, normalizedBase).toString();
    }

    if (!this.isConfigured) {
      return null;
    }

    const getCommand = new GetObjectCommand({
      Bucket: this.bucket,
      Key: storageKey,
    });

    return getSignedUrl(this.s3Client!, getCommand, {
      expiresIn: this.downloadUrlTtlSeconds,
    });
  }

  private ensureConfigured() {
    if (!this.isConfigured) {
      throw new ServiceUnavailableException(
        'Media storage is not configured yet. Add the S3-compatible storage env vars first.',
      );
    }
  }

  private validateContentType(
    mediaType: ThoughtMediaType,
    contentType: string,
  ) {
    const normalized = contentType.toLowerCase();
    const isImage = normalized.startsWith('image/');
    const isAudio = normalized.startsWith('audio/');

    if (mediaType === ThoughtMediaType.IMAGE && !isImage) {
      throw new ServiceUnavailableException(
        'Only image content types can be uploaded as image attachments.',
      );
    }

    if (mediaType === ThoughtMediaType.VOICE && !isAudio) {
      throw new ServiceUnavailableException(
        'Only audio content types can be uploaded as voice attachments.',
      );
    }
  }

  private buildStorageKey(userId: string, fileName: string) {
    const sanitizedName = fileName
      .toLowerCase()
      .replace(/[^a-z0-9.\-_]+/g, '-')
      .replace(/-+/g, '-')
      .replace(/^-|-$/g, '');

    return `thoughts/${userId}/${Date.now()}-${randomUUID()}-${sanitizedName || 'asset'}`;
  }
}
