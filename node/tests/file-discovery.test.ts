import { promises as fs } from "fs";
import path from "path";
import os from "os";
import { discoverFiles } from "../src/file-discovery";

describe("discoverFiles", () => {
  it("discovers files recursively and ignores hidden directories", async () => {
    const dir = await fs.mkdtemp(
      path.join(os.tmpdir(), "contentful-upload-test-"),
    );
    const nested = path.join(dir, "nested");
    const hidden = path.join(dir, ".hidden");
    await fs.mkdir(nested);
    await fs.mkdir(hidden);
    const fileA = path.join(dir, "a.txt");
    const fileB = path.join(nested, "b.txt");
    const fileHidden = path.join(hidden, "secret.txt");
    await fs.writeFile(fileA, "a");
    await fs.writeFile(fileB, "b");
    await fs.writeFile(fileHidden, "secret");

    const files = await discoverFiles(dir, []);
    expect(files).toContain(fileA);
    expect(files).toContain(fileB);
    expect(files).not.toContain(fileHidden);
  });
});
