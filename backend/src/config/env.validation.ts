import * as Joi from 'joi';

export const envValidationSchema = Joi.object({
  NODE_ENV: Joi.string()
    .valid('development', 'test', 'production')
    .default('development'),
  PORT: Joi.number().default(3000),
  WEB_ORIGIN: Joi.string().default('http://localhost:3001'),
  DATABASE_URL: Joi.string().default(
    'postgresql://postgres:postgres@localhost:5432/margalia',
  ),
  REDIS_URL: Joi.string().default('redis://localhost:6379'),
  STORAGE_ENDPOINT: Joi.string().allow('').default(''),
  STORAGE_REGION: Joi.string().default('auto'),
  STORAGE_BUCKET: Joi.string().allow('').default(''),
  STORAGE_ACCESS_KEY_ID: Joi.string().allow('').default(''),
  STORAGE_SECRET_ACCESS_KEY: Joi.string().allow('').default(''),
  STORAGE_PUBLIC_BASE_URL: Joi.string().allow('').default(''),
  STORAGE_UPLOAD_URL_TTL_SECONDS: Joi.number().default(900),
  STORAGE_DOWNLOAD_URL_TTL_SECONDS: Joi.number().default(3600),
  JWT_ACCESS_SECRET: Joi.string()
    .min(16)
    .default('dev-access-secret-change-me'),
  JWT_REFRESH_SECRET: Joi.string()
    .min(16)
    .default('dev-refresh-secret-change-me'),
  JWT_ACCESS_TTL_SECONDS: Joi.number().default(900),
  JWT_REFRESH_TTL_SECONDS: Joi.number().default(2_592_000),
  GOOGLE_CLIENT_ID: Joi.string().allow('').default(''),
  APPLE_CLIENT_ID: Joi.string().allow('').default(''),
  APPLE_SERVICE_ID: Joi.string().allow('').default(''),
  APPLE_ALLOWED_CLIENT_IDS: Joi.string().allow('').default(''),
});
