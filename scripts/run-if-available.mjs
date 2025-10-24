#!/usr/bin/env node
import { spawn, spawnSync } from "node:child_process";

const args = process.argv.slice(2);

if (args.length === 0) {
  console.error("run-if-available requires a command to execute.");
  process.exit(1);
}

const [command, ...commandArgs] = args;
const checkCommand = process.platform === "win32" ? "where" : "command";
const checkArgs = process.platform === "win32" ? [command] : ["-v", command];

const checkResult = spawnSync(checkCommand, checkArgs, { stdio: "ignore" });

if (checkResult.status !== 0) {
  console.log(`Skipping ${command} because it is not installed.`);
  process.exit(0);
}

const child = spawn(command, commandArgs, { stdio: "inherit" });
child.on("close", (code) => {
  process.exit(code ?? 0);
});
