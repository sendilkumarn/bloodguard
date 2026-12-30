#!/usr/bin/env node
"use strict";

const { spawnSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");

const binPath = path.join(__dirname, "bloodguard-bin");

if (!fs.existsSync(binPath)) {
  console.error(
    "bloodguard: native binary not found. Try reinstalling with `npm rebuild @sendilkumarn/bloodguard`."
  );
  process.exit(2);
}

const result = spawnSync(binPath, process.argv.slice(2), {
  stdio: "inherit",
});

if (result.error) {
  console.error(`bloodguard: failed to execute binary: ${result.error.message}`);
  process.exit(2);
}

process.exit(result.status === null ? 2 : result.status);
