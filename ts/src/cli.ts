#!/usr/bin/env node

import yargs from 'yargs';
import { hideBin } from 'yargs/helpers';
import chalk from 'chalk';
import ora from 'ora';
import { ContentfulUploader } from './uploader';
import { UploadOptions } from './types';

interface CliArgs {
  space: string;
  env: string;
  token: string;
  dir?: string;
  files?: string[];
  concurrency?: number;
  'dry-run'?: boolean;
  verbose?: boolean;
  json?: boolean;
  publish?: boolean;
}

async function main() {
  const argv = await yargs(hideBin(process.argv))
    .scriptName('contentful-upload')
    .usage('$0 [options]')
    .option('space', {
      alias: 's',
      type: 'string',
      description: 'Contentful Space ID',
      demandOption: true,
    })
    .option('env', {
      alias: 'e',
      type: 'string',
      description: 'Contentful Environment ID',
      default: 'master',
    })
    .option('token', {
      alias: 't',
      type: 'string',
      description: 'Contentful Management API Token',
      demandOption: true,
    })
    .option('dir', {
      alias: 'd',
      type: 'string',
      description: 'Directory to upload files from',
    })
    .option('files', {
      alias: 'f',
      type: 'array',
      description: 'Specific files to upload',
    })
    .option('concurrency', {
      alias: 'c',
      type: 'number',
      description: 'Number of concurrent uploads',
      default: 5,
    })
    .option('dry-run', {
      type: 'boolean',
      description: 'Show what would be uploaded without actually uploading',
      default: false,
    })
    .option('verbose', {
      alias: 'v',
      type: 'boolean',
      description: 'Enable verbose output',
      default: false,
    })
    .option('json', {
      type: 'boolean',
      description: 'Output results in JSON format',
      default: false,
    })
    .option('publish', {
      type: 'boolean',
      description: 'Publish assets after upload',
      default: true,
    })
    .check((argv) => {
      if (!argv.dir && (!argv.files || argv.files.length === 0)) {
        throw new Error('Either --dir or --files must be specified');
      }
      return true;
    })
    .help()
    .version()
    .parse();

  const args = argv as CliArgs;

  // Check for environment variables if not provided via CLI
  const spaceId = args.space || process.env.CONTENTFUL_SPACE_ID;
  const environmentId = args.env || process.env.CONTENTFUL_ENV_ID || 'master';
  const accessToken = args.token || process.env.CONTENTFUL_CMA_TOKEN;

  if (!spaceId || !accessToken) {
    console.error(chalk.red('Error: Missing required parameters'));
    console.error('Please provide --space and --token, or set CONTENTFUL_SPACE_ID and CONTENTFUL_CMA_TOKEN environment variables');
    process.exit(1);
  }

  const options: UploadOptions = {
    spaceId,
    environmentId,
    accessToken,
    directory: args.dir,
    files: args.files as string[],
    concurrency: args.concurrency,
    dryRun: args['dry-run'],
    verbose: args.verbose,
    json: args.json,
    publish: args.publish,
  };

  const spinner = ora('Initializing upload...').start();

  try {
    const uploader = new ContentfulUploader(options);
    const stats = await uploader.upload();

    spinner.stop();

    if (stats.failed > 0) {
      process.exit(1);
    }
  } catch (error) {
    spinner.stop();
    console.error(chalk.red('Upload failed:'), error instanceof Error ? error.message : 'Unknown error');
    process.exit(1);
  }
}

if (require.main === module) {
  main().catch((error) => {
    console.error(chalk.red('Fatal error:'), error);
    process.exit(1);
  });
}