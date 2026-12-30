#!/usr/bin/env node
"use strict";

const crypto = require("node:crypto");
const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const https = require("node:https");
const os = require("node:os");
const path = require("node:path");

const pkg = require("./package.json");
const REPO = process.env.BLOODGUARD_REPO || "sendilkumarn/bloodguard";
const VERSION = pkg.version;
const TAG = `v${VERSION}`;

function resolveTarget() {
  const platform = process.platform;
  const arch = process.arch;

  if (platform === "darwin" && arch === "arm64") return "aarch64-apple-darwin";
  if (platform === "darwin" && arch === "x64") return "x86_64-apple-darwin";
  if (platform === "linux" && arch === "x64") return "x86_64-unknown-linux-gnu";
  if (platform === "linux" && arch === "arm64") return "aarch64-unknown-linux-gnu";

  throw new Error(`Unsupported platform/arch: ${platform}/${arch}`);
}

function downloadBuffer(url, redirects = 5) {
  return new Promise((resolve, reject) => {
    if (redirects <= 0) {
      reject(new Error(`Too many redirects for ${url}`));
      return;
    }
    https
      .get(
        url,
        { headers: { "User-Agent": "bloodguard-npm-installer" } },
        (res) => {
          if (
            res.statusCode >= 300 &&
            res.statusCode < 400 &&
            res.headers.location
          ) {
            res.resume();
            resolve(downloadBuffer(res.headers.location, redirects - 1));
            return;
          }
          if (res.statusCode !== 200) {
            res.resume();
            reject(new Error(`HTTP ${res.statusCode} fetching ${url}`));
            return;
          }
          const chunks = [];
          res.on("data", (c) => chunks.push(c));
          res.on("end", () => resolve(Buffer.concat(chunks)));
          res.on("error", reject);
        }
      )
      .on("error", reject);
  });
}

async function main() {
  if (process.env.BLOODGUARD_SKIP_DOWNLOAD === "1") {
    return;
  }

  const target = resolveTarget();
  const archive = `bloodguard-${TAG}-${target}.tar.gz`;
  const baseUrl = `https://github.com/${REPO}/releases/download/${TAG}`;

  const data = await downloadBuffer(`${baseUrl}/${archive}`);

  try {
    const sumsBuf = await downloadBuffer(`${baseUrl}/SHA256SUMS.txt`);
    const sumsText = sumsBuf.toString("utf8");
    const line = sumsText
      .split(/\r?\n/)
      .find((l) => l.trim().endsWith(` ${archive}`) || l.trim().endsWith(`*${archive}`));
    if (line) {
      const expected = line.trim().split(/\s+/)[0].toLowerCase();
      const actual = crypto.createHash("sha256").update(data).digest("hex");
      if (expected !== actual) {
        throw new Error(
          `SHA-256 mismatch for ${archive}: expected ${expected}, got ${actual}`
        );
      }
    }
  } catch (err) {
    if (err.message.startsWith("SHA-256 mismatch")) {
      throw err;
    }
    // Checksum file unavailable; continue.
  }

  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "bloodguard-"));
  try {
    const archivePath = path.join(tmpDir, archive);
    fs.writeFileSync(archivePath, data);
    execFileSync("tar", ["-xzf", archivePath, "-C", tmpDir], {
      stdio: "inherit",
    });

    const extracted = path.join(tmpDir, "bloodguard");
    const dest = path.join(__dirname, "bin", "bloodguard-bin");
    fs.copyFileSync(extracted, dest);
    fs.chmodSync(dest, 0o755);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
}

main().catch((err) => {
  console.error(`bloodguard postinstall failed: ${err.message}`);
  process.exit(1);
});
