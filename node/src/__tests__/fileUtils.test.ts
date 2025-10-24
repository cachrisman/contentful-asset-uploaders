import { discoverFiles, validateFile, isImageFile, isVideoFile, isAudioFile } from '../utils/fileUtils';
import * as fs from 'fs';

// Mock fs module
jest.mock('fs');
const mockedFs = fs as jest.Mocked<typeof fs>;

describe('fileUtils', () => {
  describe('discoverFiles', () => {
    beforeEach(() => {
      mockedFs.readdirSync.mockReturnValue([
        { name: 'test1.jpg', isFile: () => true, isDirectory: () => false },
        { name: 'test2.png', isFile: () => true, isDirectory: () => false },
        { name: 'subdir', isFile: () => false, isDirectory: () => true },
      ] as any);

      mockedFs.statSync.mockReturnValue({
        isFile: () => true,
        isDirectory: () => false,
        size: 1024,
      } as any);
    });

    it('should discover files in directory', () => {
      const files = discoverFiles('/test/dir');
      
      expect(files).toHaveLength(2);
      expect(files[0].name).toBe('test1.jpg');
      expect(files[1].name).toBe('test2.png');
    });

    it('should filter files by patterns', () => {
      const files = discoverFiles('/test/dir', ['*.jpg']);
      
      expect(files).toHaveLength(1);
      expect(files[0].name).toBe('test1.jpg');
    });
  });

  describe('validateFile', () => {
    it('should return true for valid file', () => {
      mockedFs.statSync.mockReturnValue({
        isFile: () => true,
        size: 1024,
      } as any);

      expect(validateFile('/test/file.jpg')).toBe(true);
    });

    it('should return false for invalid file', () => {
      mockedFs.statSync.mockImplementation(() => {
        throw new Error('File not found');
      });

      expect(validateFile('/test/nonexistent.jpg')).toBe(false);
    });
  });

  describe('file type detection', () => {
    it('should detect image files', () => {
      expect(isImageFile('test.jpg')).toBe(true);
      expect(isImageFile('test.png')).toBe(true);
      expect(isImageFile('test.gif')).toBe(true);
      expect(isImageFile('test.txt')).toBe(false);
    });

    it('should detect video files', () => {
      expect(isVideoFile('test.mp4')).toBe(true);
      expect(isVideoFile('test.avi')).toBe(true);
      expect(isVideoFile('test.mov')).toBe(true);
      expect(isVideoFile('test.txt')).toBe(false);
    });

    it('should detect audio files', () => {
      expect(isAudioFile('test.mp3')).toBe(true);
      expect(isAudioFile('test.wav')).toBe(true);
      expect(isAudioFile('test.flac')).toBe(true);
      expect(isAudioFile('test.txt')).toBe(false);
    });
  });
});