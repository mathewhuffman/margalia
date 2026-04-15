const parseNumber = (value: string | undefined, fallback: number) => {
  const parsedValue = Number.parseInt(value ?? '', 10);

  return Number.isNaN(parsedValue) ? fallback : parsedValue;
};

const parseStringList = (value: string | undefined) => {
  return (value ?? '')
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
};

export default () => ({
  app: {
    nodeEnv: process.env.NODE_ENV ?? 'development',
    port: parseNumber(process.env.PORT, 3000),
    apiPrefix: 'api',
    webOrigin: process.env.WEB_ORIGIN ?? 'http://localhost:3001',
  },
  database: {
    url:
      process.env.DATABASE_URL ??
      'postgresql://postgres:postgres@localhost:5432/margalia',
  },
  redis: {
    url: process.env.REDIS_URL ?? 'redis://localhost:6379',
  },
  storage: {
    endpoint: process.env.STORAGE_ENDPOINT ?? '',
    region: process.env.STORAGE_REGION ?? 'auto',
    bucket: process.env.STORAGE_BUCKET ?? '',
    accessKeyId: process.env.STORAGE_ACCESS_KEY_ID ?? '',
    secretAccessKey: process.env.STORAGE_SECRET_ACCESS_KEY ?? '',
    publicBaseUrl: process.env.STORAGE_PUBLIC_BASE_URL ?? '',
    uploadUrlTtlSeconds: parseNumber(
      process.env.STORAGE_UPLOAD_URL_TTL_SECONDS,
      900,
    ),
    downloadUrlTtlSeconds: parseNumber(
      process.env.STORAGE_DOWNLOAD_URL_TTL_SECONDS,
      3600,
    ),
  },
  auth: {
    accessTokenSecret:
      process.env.JWT_ACCESS_SECRET ?? 'dev-access-secret-change-me',
    refreshTokenSecret:
      process.env.JWT_REFRESH_SECRET ?? 'dev-refresh-secret-change-me',
    accessTokenTtlSeconds: parseNumber(process.env.JWT_ACCESS_TTL_SECONDS, 900),
    refreshTokenTtlSeconds: parseNumber(
      process.env.JWT_REFRESH_TTL_SECONDS,
      2_592_000,
    ),
    googleClientId: process.env.GOOGLE_CLIENT_ID ?? '',
    appleClientId: process.env.APPLE_CLIENT_ID ?? '',
    appleServiceId: process.env.APPLE_SERVICE_ID ?? '',
    appleAllowedClientIds: parseStringList(
      process.env.APPLE_ALLOWED_CLIENT_IDS,
    ),
  },
});
