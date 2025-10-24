import path from "path";
import os from "os";
import { promises as fs } from "fs";
import { runUploader } from "../src/uploader";
import type { CliConfig } from "../src/config";

describe("runUploader", () => {
  it("performs dry-run without calling Contentful", async () => {
    const dir = await fs.mkdtemp(
      path.join(os.tmpdir(), "contentful-upload-test-"),
    );
    const filePath = path.join(dir, "a.txt");
    await fs.writeFile(filePath, "content");

    const config: CliConfig = {
      spaceId: "space",
      environmentId: "env",
      token: "token",
      directory: dir,
      files: [],
      concurrency: 2,
      dryRun: true,
      verbose: false,
      json: false,
      retries: 1,
    };

    const summary = await runUploader(config);
    expect(summary.total).toBe(1);
    expect(summary.failed).toBe(0);
    expect(summary.succeeded).toBe(1);
    expect(summary.results[0].assetId).toBeNull();
  });
});
