export interface UploadOptions {
  spaceId: string;
  environmentId: string;
  accessToken: string;
  directory?: string;
  files?: string[];
  concurrency?: number;
  dryRun?: boolean;
  verbose?: boolean;
  json?: boolean;
  publish?: boolean;
}

export interface UploadResult {
  success: boolean;
  assetId?: string;
  url?: string;
  error?: string;
  file: string;
  size: number;
}

export interface UploadStats {
  total: number;
  successful: number;
  failed: number;
  skipped: number;
  duration: number;
}

export interface RetryOptions {
  maxRetries: number;
  baseDelay: number;
  maxDelay: number;
  backoffFactor: number;
}

export interface FileInfo {
  path: string;
  name: string;
  size: number;
  mimeType: string;
  relativePath: string;
}