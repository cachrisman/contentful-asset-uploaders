import { createClient } from 'contentful-management';
import * as fs from 'fs';
import * as path from 'path';
import pLimit from 'p-limit';
import { UploadOptions, UploadResult, UploadStats, FileInfo } from './types';
import { RetryManager } from './utils/retryUtils';
import { discoverFiles, validateFile } from './utils/fileUtils';

export class ContentfulUploader {
  private options: UploadOptions;
  private retryManager: RetryManager;

  constructor(options: UploadOptions) {
    this.options = {
      concurrency: 5,
      publish: true,
      ...options,
    };
    this.retryManager = new RetryManager();
  }

  async upload(): Promise<UploadStats> {
    const startTime = Date.now();
    const files = await this.discoverFiles();
    
    if (files.length === 0) {
      console.log('No files found to upload.');
      return {
        total: 0,
        successful: 0,
        failed: 0,
        skipped: 0,
        duration: 0,
      };
    }

    console.log(`Found ${files.length} files to upload.`);
    
    if (this.options.dryRun) {
      console.log('Dry run mode - files that would be uploaded:');
      files.forEach(file => {
        console.log(`  - ${file.relativePath} (${file.size} bytes, ${file.mimeType})`);
      });
      return {
        total: files.length,
        successful: 0,
        failed: 0,
        skipped: files.length,
        duration: Date.now() - startTime,
      };
    }

    const limit = pLimit(this.options.concurrency!);
    const results: UploadResult[] = [];

    const uploadPromises = files.map(file => 
      limit(() => this.uploadFile(file))
    );

    const uploadResults = await Promise.allSettled(uploadPromises);
    
    uploadResults.forEach((result, index) => {
      if (result.status === 'fulfilled') {
        results.push(result.value);
      } else {
        results.push({
          success: false,
          error: result.reason?.message || 'Unknown error',
          file: files[index].path,
          size: files[index].size,
        });
      }
    });

    const stats = this.calculateStats(results, Date.now() - startTime);
    this.printResults(results, stats);
    
    return stats;
  }

  private async discoverFiles(): Promise<FileInfo[]> {
    if (this.options.files && this.options.files.length > 0) {
      const files: FileInfo[] = [];
      
      for (const filePath of this.options.files) {
        if (validateFile(filePath)) {
          const stats = fs.statSync(filePath);
          const mimeType = require('mime-types').lookup(filePath) || 'application/octet-stream';
          
          files.push({
            path: filePath,
            name: path.basename(filePath),
            size: stats.size,
            mimeType,
            relativePath: path.basename(filePath),
          });
        } else {
          console.warn(`File not found or invalid: ${filePath}`);
        }
      }
      
      return files;
    }
    
    if (this.options.directory) {
      return discoverFiles(this.options.directory);
    }
    
    throw new Error('Either --dir or --files must be specified');
  }

  private async uploadFile(file: FileInfo): Promise<UploadResult> {
    try {
      return await this.retryManager.execute(async () => {
        const client = createClient({
          accessToken: this.options.accessToken,
        });

        const space = await client.getSpace(this.options.spaceId);
        const environment = await space.getEnvironment(this.options.environmentId);

        const fileBuffer = fs.readFileSync(file.path);
        
        const upload = await environment.createUpload({
          file: fileBuffer,
        });

        const asset = await environment.createAsset({
          fields: {
            title: {
              [this.options.environmentId]: file.name,
            },
            file: {
              [this.options.environmentId]: {
                fileName: file.name,
                contentType: file.mimeType,
                uploadFrom: {
                  sys: {
                    type: 'Link',
                    linkType: 'Upload',
                    id: upload.sys.id,
                  },
                },
              },
            },
          },
        });

        const processedAsset = await asset.processForAllLocales();
        await processedAsset.publish();

        if (this.options.verbose) {
          console.log(`✓ Uploaded: ${file.relativePath} -> ${processedAsset.sys.id}`);
        }

        return {
          success: true,
          assetId: processedAsset.sys.id,
          url: processedAsset.fields.file[this.options.environmentId]?.url,
          file: file.path,
          size: file.size,
        };
      }, `Upload ${file.relativePath}`);
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : 'Unknown error';
      
      if (this.options.verbose) {
        console.error(`✗ Failed: ${file.relativePath} - ${errorMessage}`);
      }

      return {
        success: false,
        error: errorMessage,
        file: file.path,
        size: file.size,
      };
    }
  }

  private calculateStats(results: UploadResult[], duration: number): UploadStats {
    const successful = results.filter(r => r.success).length;
    const failed = results.filter(r => !r.success).length;
    const skipped = this.options.dryRun ? results.length : 0;

    return {
      total: results.length,
      successful,
      failed,
      skipped,
      duration,
    };
  }

  private printResults(results: UploadResult[], stats: UploadStats): void {
    if (this.options.json) {
      console.log(JSON.stringify({
        stats,
        results: results.map(r => ({
          success: r.success,
          assetId: r.assetId,
          url: r.url,
          file: r.file,
          size: r.size,
          error: r.error,
        })),
      }, null, 2));
      return;
    }

    console.log('\n=== Upload Results ===');
    console.log(`Total: ${stats.total}`);
    console.log(`Successful: ${stats.successful}`);
    console.log(`Failed: ${stats.failed}`);
    console.log(`Skipped: ${stats.skipped}`);
    console.log(`Duration: ${(stats.duration / 1000).toFixed(2)}s`);

    if (stats.failed > 0) {
      console.log('\nFailed uploads:');
      results
        .filter(r => !r.success)
        .forEach(r => console.log(`  - ${r.file}: ${r.error}`));
    }
  }
}