import { Injectable } from '@nestjs/common';

interface OpenLibraryBookDoc {
  key?: string;
  title?: string;
  author_name?: string[];
  cover_i?: number;
  first_publish_year?: number;
}

interface OpenLibrarySearchResponse {
  numFound?: number;
  docs?: OpenLibraryBookDoc[];
}

interface OpenLibraryTrendingResponse {
  works?: OpenLibraryBookDoc[];
}

interface OpenLibraryTextValue {
  value?: string;
}

interface OpenLibraryWorkResponse {
  key?: string;
  title?: string;
  description?: string | OpenLibraryTextValue;
  covers?: number[];
  first_publish_date?: string;
}

export interface ExternalBookMetadata {
  metadataKey: string;
  title: string;
  author: string;
  coverUrl?: string;
  description?: string;
  publishedYear?: number;
}

@Injectable()
export class OpenLibraryBooksService {
  private readonly baseUrl = 'https://openlibrary.org';

  async searchBooks(query: string, page: number, limit: number) {
    const response = await this.fetchJson<OpenLibrarySearchResponse>(
      '/search.json',
      {
        q: query,
        page: String(page),
        limit: String(limit),
      },
    );

    const items = this.normalizeBooks(response.docs ?? []);

    return {
      items,
      total: response.numFound ?? items.length,
    };
  }

  async getTrendingBooks(limit: number) {
    const response = await this.fetchJson<OpenLibraryTrendingResponse>(
      '/trending/daily.json',
      {
        limit: String(limit),
      },
    );

    return this.normalizeBooks(response.works ?? []).slice(0, limit);
  }

  async getWorkDetail(metadataKey: string) {
    const normalizedKey = metadataKey.startsWith('/works/')
      ? metadataKey
      : `/works/${metadataKey.replace(/^\/+/, '')}`;

    const response = await this.fetchJson<OpenLibraryWorkResponse>(
      `${normalizedKey}.json`,
    );

    return {
      metadataKey: normalizedKey,
      title: response.title?.trim() ?? '',
      author: 'Unknown author',
      coverUrl: this.coverUrlFromId(response.covers?.[0]),
      description: this.extractDescription(response.description),
      publishedYear: this.parseYear(response.first_publish_date),
    };
  }

  private normalizeBooks(items: OpenLibraryBookDoc[]) {
    return items
      .map((item): ExternalBookMetadata | null => {
        const metadataKey = item.key?.trim();
        const title = item.title?.trim();

        if (!metadataKey || !title) {
          return null;
        }

        const authors = item.author_name
          ?.map((author) => author.trim())
          .filter((author) => author.length > 0);

        return {
          metadataKey,
          title,
          author:
            authors != null && authors.length > 0
              ? authors.join(', ')
              : 'Unknown author',
          coverUrl: this.coverUrlFromId(item.cover_i),
          publishedYear: item.first_publish_year,
        };
      })
      .filter((item): item is ExternalBookMetadata => item != null);
  }

  private coverUrlFromId(coverId?: number) {
    if (!coverId) {
      return undefined;
    }

    return `https://covers.openlibrary.org/b/id/${coverId}-L.jpg`;
  }

  private extractDescription(description?: string | OpenLibraryTextValue) {
    if (typeof description === 'string') {
      const trimmed = description.trim();
      return trimmed.length > 0 ? trimmed : undefined;
    }

    const value = description?.value?.trim();
    return value != null && value.length > 0 ? value : undefined;
  }

  private parseYear(value?: string) {
    if (!value) {
      return undefined;
    }

    const match = value.match(/\b(\d{4})\b/);
    if (!match) {
      return undefined;
    }

    return Number.parseInt(match[1], 10);
  }

  private async fetchJson<T>(
    path: string,
    query?: Record<string, string>,
  ): Promise<T> {
    const url = new URL(path, this.baseUrl);

    if (query != null) {
      Object.entries(query).forEach(([key, value]) => {
        url.searchParams.set(key, value);
      });
    }

    const response = await fetch(url, {
      headers: {
        Accept: 'application/json',
      },
    });

    if (!response.ok) {
      throw new Error(`Open Library request failed with ${response.status}.`);
    }

    return (await response.json()) as T;
  }
}
