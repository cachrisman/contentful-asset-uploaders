#!/usr/bin/env node
import { parseConfig } from "./config";
import { runUploader } from "./uploader";

async function main(): Promise<void> {
  try {
    const config = parseConfig();
    const summary = await runUploader(config);
    if (config.json) {
      console.log(JSON.stringify(summary, null, 2));
    } else {
      console.log(
        `Processed ${summary.total} files in ${summary.durationMs}ms`,
      );
      console.log(`Succeeded: ${summary.succeeded}, Failed: ${summary.failed}`);
      if (summary.failed > 0) {
        for (const result of summary.results.filter((r) => r.error)) {
          console.error(`- ${result.file}: ${result.error}`);
        }
      }
    }
  } catch (error) {
    console.error(
      "Upload failed:",
      error instanceof Error ? error.message : error,
    );
    process.exit(1);
  }
}

void main();
