import * as fs from 'fs';
import * as path from 'path';
import * as mime from 'mime-types';
import { FileInfo } from '../types';

export function discoverFiles(directory: string, patterns?: string[]): FileInfo[] {
  const files: FileInfo[] = [];
  
  function scanDir(dir: string, relativePath: string = ''): void {
    const entries = fs.readdirSync(dir, { withFileTypes: true });
    
    for (const entry of entries) {
      const fullPath = path.join(dir, entry.name);
      const relativeFilePath = path.join(relativePath, entry.name);
      
      if (entry.isDirectory()) {
        scanDir(fullPath, relativeFilePath);
      } else if (entry.isFile()) {
        const stats = fs.statSync(fullPath);
        const mimeType = mime.lookup(fullPath) || 'application/octet-stream';
        
        files.push({
          path: fullPath,
          name: entry.name,
          size: stats.size,
          mimeType,
          relativePath: relativeFilePath,
        });
      }
    }
  }
  
  scanDir(directory);
  
  if (patterns && patterns.length > 0) {
    return files.filter(file => 
      patterns.some(pattern => 
        file.relativePath.includes(pattern) || 
        file.name.includes(pattern)
      )
    );
  }
  
  return files;
}

export function validateFile(filePath: string): boolean {
  try {
    const stats = fs.statSync(filePath);
    return stats.isFile() && stats.size > 0;
  } catch {
    return false;
  }
}

export function getFileExtension(filePath: string): string {
  return path.extname(filePath).toLowerCase();
}

export function isImageFile(filePath: string): boolean {
  const imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg', '.bmp', '.tiff'];
  return imageExtensions.includes(getFileExtension(filePath));
}

export function isVideoFile(filePath: string): boolean {
  const videoExtensions = ['.mp4', '.avi', '.mov', '.wmv', '.flv', '.webm', '.mkv'];
  return videoExtensions.includes(getFileExtension(filePath));
}

export function isAudioFile(filePath: string): boolean {
  const audioExtensions = ['.mp3', '.wav', '.flac', '.aac', '.ogg', '.m4a'];
  return audioExtensions.includes(getFileExtension(filePath));
}