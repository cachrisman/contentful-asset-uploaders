import { ContentfulUploader } from '../uploader';
import { UploadOptions } from '../types';
import * as fs from 'fs';
import * as path from 'path';

// Mock the contentful-management module
jest.mock('contentful-management', () => ({
  createClient: jest.fn(() => ({
    getSpace: jest.fn(() => ({
      getEnvironment: jest.fn(() => ({
        createUpload: jest.fn(() => ({ sys: { id: 'upload-123' } })),
        createAsset: jest.fn(() => ({
          processForAllLocales: jest.fn(() => ({
            publish: jest.fn(() => ({
              sys: { id: 'asset-123' },
              fields: {
                file: {
                  master: { url: 'https://example.com/file.jpg' }
                }
              }
            }))
          }))
        }))
      }))
    }))
  }))
}));

// Mock fs module
jest.mock('fs');
const mockedFs = fs as jest.Mocked<typeof fs>;

describe('ContentfulUploader', () => {
  let uploader: ContentfulUploader;
  let options: UploadOptions;

  beforeEach(() => {
    options = {
      spaceId: 'test-space',
      environmentId: 'master',
      accessToken: 'test-token',
      directory: '/test/dir',
      concurrency: 2,
      dryRun: false,
      verbose: false,
      json: false,
      publish: true,
    };

    // Mock file system operations
    mockedFs.readdirSync.mockReturnValue([
      { name: 'test1.jpg', isFile: () => true, isDirectory: () => false },
      { name: 'test2.png', isFile: () => true, isDirectory: () => false },
    ] as any);

    mockedFs.statSync.mockReturnValue({
      isFile: () => true,
      isDirectory: () => false,
      size: 1024,
    } as any);

    mockedFs.readFileSync.mockReturnValue(Buffer.from('test file content'));

    uploader = new ContentfulUploader(options);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('upload', () => {
    it('should upload files successfully', async () => {
      const stats = await uploader.upload();
      
      expect(stats.total).toBe(2);
      expect(stats.successful).toBe(2);
      expect(stats.failed).toBe(0);
      expect(stats.duration).toBeGreaterThan(0);
    });

    it('should handle dry run mode', async () => {
      options.dryRun = true;
      uploader = new ContentfulUploader(options);

      const stats = await uploader.upload();
      
      expect(stats.total).toBe(2);
      expect(stats.successful).toBe(0);
      expect(stats.failed).toBe(0);
      expect(stats.skipped).toBe(2);
    });

    it('should handle empty directory', async () => {
      mockedFs.readdirSync.mockReturnValue([]);
      
      const stats = await uploader.upload();
      
      expect(stats.total).toBe(0);
      expect(stats.successful).toBe(0);
      expect(stats.failed).toBe(0);
      expect(stats.skipped).toBe(0);
    });
  });
});