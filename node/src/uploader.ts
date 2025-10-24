import { createClient, type Asset } from "contentful-management";
import path from "path";
import { readFile } from "fs/promises";
import pLimit from "p-limit";
import type { CliConfig } from "./config";
import { discoverFiles } from "./file-discovery";
import { Logger } from "./logger";
import { withRetry } from "./retry";

export interface UploadResult {
  file: string;
  assetId: string | null;
  published: boolean;
  error?: string;
}

export interface UploadSummary {
  results: UploadResult[];
  total: number;
  succeeded: number;
  failed: number;
  durationMs: number;
}

export async function runUploader(
  config: CliConfig,
  logger = new Logger(config.verbose),
): Promise<UploadSummary> {
  const files = await discoverFiles(config.directory, config.files);
  if (files.length === 0) {
    throw new Error("No files found to upload");
  }

  const start = Date.now();
  const results: UploadResult[] = [];
  const limit = pLimit(config.concurrency);

  let environment: any;

  if (!config.dryRun) {
    const client = createClient({ accessToken: config.token });
    const space = await client.getSpace(config.spaceId);
    environment = await space.getEnvironment(config.environmentId);
  }

  await Promise.all(
    files.map((filePath) =>
      limit(async () => {
        try {
          if (config.dryRun) {
            logger.info(`[dry-run] Would upload ${filePath}`);
            results.push({ file: filePath, assetId: null, published: false });
            return;
          }

          const asset = await uploadWithRetry(filePath, environment!, config);
          logger.info(`Uploaded ${filePath} -> asset ${asset.sys.id}`);
          results.push({
            file: filePath,
            assetId: asset.sys.id,
            published: true,
          });
        } catch (error) {
          const message =
            error instanceof Error ? error.message : String(error);
          logger.error(`Failed to upload ${filePath}`, error);
          results.push({
            file: filePath,
            assetId: null,
            published: false,
            error: message,
          });
        }
      }),
    ),
  );

  const succeeded = results.filter((r) => !r.error).length;
  const failed = results.length - succeeded;
  const durationMs = Date.now() - start;

  return { results, total: results.length, succeeded, failed, durationMs };
}

async function uploadWithRetry(
  filePath: string,
  environment: any,
  config: CliConfig,
): Promise<Asset> {
  const filename = path.basename(filePath);
  const fileBuffer = await readFile(filePath);

  return withRetry(
    async () => {
      const asset = await environment.createAssetFromFiles({
        fields: {
          title: {
            "en-US": filename,
          },
          file: {
            "en-US": {
              contentType: getContentType(filename),
              fileName: filename,
              file: fileBuffer,
            },
          },
        },
      });

      await asset.processForAllLocales();
      const published = await asset.publish();
      return published;
    },
    {
      retries: config.retries,
    },
  );
}

function getContentType(filename: string): string {
  const ext = path.extname(filename).toLowerCase();
  switch (ext) {
    case ".png":
      return "image/png";
    case ".jpg":
    case ".jpeg":
      return "image/jpeg";
    case ".gif":
      return "image/gif";
    case ".svg":
      return "image/svg+xml";
    case ".mp4":
      return "video/mp4";
    case ".pdf":
      return "application/pdf";
    default:
      return "application/octet-stream";
  }
}
