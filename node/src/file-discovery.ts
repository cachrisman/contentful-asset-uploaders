import { promises as fs } from "fs";
import path from "path";

export async function discoverFiles(
  directory?: string,
  explicitFiles: string[] = [],
): Promise<string[]> {
  const files: string[] = [];

  if (explicitFiles.length > 0) {
    for (const file of explicitFiles) {
      files.push(path.resolve(file));
    }
  }

  if (directory) {
    const absoluteDir = path.resolve(directory);
    const stack: string[] = [absoluteDir];

    while (stack.length > 0) {
      const current = stack.pop();
      if (!current) continue;
      const stats = await fs.stat(current);
      if (stats.isDirectory()) {
        const entries = await fs.readdir(current);
        for (const entry of entries) {
          if (entry.startsWith(".")) {
            continue;
          }
          stack.push(path.join(current, entry));
        }
      } else if (stats.isFile()) {
        files.push(current);
      }
    }
  }

  const unique = Array.from(new Set(files));
  unique.sort();
  return unique;
}
