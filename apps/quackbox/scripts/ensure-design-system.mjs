#!/usr/bin/env node
// Builds libs/quackbox-design-system if its dist/ is missing or its inputs
// changed since the last build. Runs before `vite` / `vite build`, so it also
// covers `cargo tauri dev` and `cargo tauri build` (via beforeDev/BuildCommand).
//
// Change detection hashes file contents (not mtimes), so a git checkout that
// only touches timestamps does not trigger a rebuild. Set FORCE_DS_BUILD=1 to
// rebuild anyway.

import { createHash } from "node:crypto"
import { existsSync, readdirSync, readFileSync, statSync, writeFileSync } from "node:fs"
import { join, relative, resolve, dirname } from "node:path"
import { fileURLToPath } from "node:url"
import { spawnSync } from "node:child_process"

const here = dirname(fileURLToPath(import.meta.url))
const libDir = resolve(here, "../../../libs/quackbox-design-system")
const distDir = join(libDir, "dist")
const stampFile = join(distDir, ".build-hash")

// Everything that affects the library's build output.
const inputs = ["src", "package.json", "vite.config.ts", "tsconfig.json", "tsconfig.app.json", "tsconfig.node.json"]

function walk(path, out) {
  if (!existsSync(path)) return
  if (statSync(path).isDirectory()) {
    for (const name of readdirSync(path).sort()) {
      if (name === ".DS_Store") continue
      walk(join(path, name), out)
    }
  } else {
    out.push(path)
  }
}

function hashInputs() {
  const files = []
  for (const input of inputs) walk(join(libDir, input), files)
  const hash = createHash("sha256")
  for (const file of files) {
    hash.update(relative(libDir, file))
    hash.update("\0")
    hash.update(readFileSync(file))
    hash.update("\0")
  }
  return hash.digest("hex")
}

const current = hashInputs()
const previous = existsSync(stampFile) ? readFileSync(stampFile, "utf8").trim() : null
const entry = join(distDir, "quackbox-design-system.es.js")

if (!process.env.FORCE_DS_BUILD && previous === current && existsSync(entry)) {
  console.log("[design-system] up to date, skipping build")
  process.exit(0)
}

const reason = !existsSync(entry) ? "not built yet" : previous ? "sources changed" : "no build stamp"
console.log(`[design-system] building (${reason})...`)

// Use bun when it's available (the repo's package manager), otherwise npm.
const hasBun = spawnSync("bun", ["--version"], { stdio: "ignore" }).status === 0
const [cmd, args] = hasBun ? ["bun", ["run", "build"]] : ["npm", ["run", "build"]]
const result = spawnSync(cmd, args, { cwd: libDir, stdio: "inherit" })

if (result.status !== 0) {
  console.error("[design-system] build failed")
  process.exit(result.status ?? 1)
}

writeFileSync(stampFile, current + "\n")
console.log("[design-system] build complete")
