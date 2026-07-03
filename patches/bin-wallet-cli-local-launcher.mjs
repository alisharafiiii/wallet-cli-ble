#!/usr/bin/env node
// local-build launcher — runs the bunli-compiled standalone binary from ./dist
// (the stock stub looks for @ledgerhq/wallet-cli-<platform> npm packages, which
// only exist for published releases, not PR builds)
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import path from "node:path";

const dir = path.dirname(fileURLToPath(import.meta.url));
const exe = path.join(dir, "..", "dist", `${process.platform}-${process.arch}`.replace("win32", "windows"), "cli");

const result = spawnSync(exe, process.argv.slice(2), { stdio: "inherit" });
if (result.error) {
  console.error(result.error.message);
  process.exit(1);
}
process.exit(typeof result.status === "number" ? result.status : 1);
