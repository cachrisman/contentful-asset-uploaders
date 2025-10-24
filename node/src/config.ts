import { hideBin } from "yargs/helpers";
import yargs from "yargs";

export interface CliConfig {
  spaceId: string;
  environmentId: string;
  token: string;
  directory?: string;
  files: string[];
  concurrency: number;
  dryRun: boolean;
  verbose: boolean;
  json: boolean;
  retries: number;
}

const DEFAULT_CONCURRENCY = 5;
const DEFAULT_RETRIES = 3;

export function parseConfig(argv = process.argv): CliConfig {
  const env = process.env;
  const parser = yargs(hideBin(argv))
    .scriptName("contentful-uploader-node")
    .usage("$0 [options]")
    .option("space", {
      type: "string",
      description: "Contentful space ID",
      default: env.CONTENTFUL_SPACE_ID,
    })
    .option("env", {
      type: "string",
      description: "Contentful environment ID",
      default: env.CONTENTFUL_ENV_ID,
    })
    .option("token", {
      type: "string",
      description: "Contentful CMA access token",
      default: env.CONTENTFUL_CMA_TOKEN,
    })
    .option("dir", {
      type: "string",
      description: "Directory containing files to upload",
    })
    .option("files", {
      type: "string",
      description: "Comma-separated list of files to upload",
    })
    .option("concurrency", {
      type: "number",
      description: "Maximum concurrent uploads",
      default: DEFAULT_CONCURRENCY,
    })
    .option("dry-run", {
      type: "boolean",
      description: "Simulate uploads without calling Contentful",
      default: false,
    })
    .option("verbose", {
      type: "boolean",
      description: "Enable verbose logging",
      default: false,
    })
    .option("json", {
      type: "boolean",
      description: "Emit JSON output",
      default: false,
    })
    .option("retries", {
      type: "number",
      description: "Maximum number of retries for failed uploads",
      default: DEFAULT_RETRIES,
    })
    .check((args) => {
      if (!args.space) {
        throw new Error(
          "Missing required option: --space or CONTENTFUL_SPACE_ID",
        );
      }
      if (!args.env) {
        throw new Error("Missing required option: --env or CONTENTFUL_ENV_ID");
      }
      if (!args.token) {
        throw new Error(
          "Missing required option: --token or CONTENTFUL_CMA_TOKEN",
        );
      }
      if (!args.dir && !args.files) {
        throw new Error("Provide either --dir or --files");
      }
      return true;
    })
    .help();

  const parsed = parser.parseSync();
  const files = parsed.files
    ? parsed.files
        .split(",")
        .map((f) => f.trim())
        .filter(Boolean)
    : [];

  return {
    spaceId: parsed.space as string,
    environmentId: parsed.env as string,
    token: parsed.token as string,
    directory: parsed.dir as string | undefined,
    files,
    concurrency: parsed.concurrency as number,
    dryRun: Boolean(parsed["dry-run"]),
    verbose: Boolean(parsed.verbose),
    json: Boolean(parsed.json),
    retries: parsed.retries as number,
  };
}

export function sanitizeFilename(name: string): string {
  return name.replace(/[^a-zA-Z0-9_.-]+/g, "-");
}
