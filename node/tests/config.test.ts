import { parseConfig } from "../src/config";

describe("parseConfig", () => {
  it("parses required options", () => {
    const argv = [
      "node",
      "index.ts",
      "--space",
      "space",
      "--env",
      "env",
      "--token",
      "token",
      "--files",
      "a.txt,b.txt",
    ];

    const config = parseConfig(argv);
    expect(config.spaceId).toBe("space");
    expect(config.environmentId).toBe("env");
    expect(config.token).toBe("token");
    expect(config.files).toEqual(["a.txt", "b.txt"]);
  });
});
