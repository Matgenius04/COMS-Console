#!/usr/bin/env bun
// Builds libs/quackbox-design-system when its dist/ is missing or its sources
// changed since the last build (compared by content hash, so timestamp-only
// changes don't count). Runs before `vite` / `vite build`, so it also covers
// `cargo tauri dev` and `cargo tauri build`. FORCE_DS_BUILD=1 rebuilds anyway.
import { $, CryptoHasher, Glob } from "bun"
import { dirname } from "node:path"

// Find the library through its workspace package name instead of a relative path.
const lib = dirname(Bun.resolveSync("@coms-console/quackbox-design-system/package.json", import.meta.dir))
const stamp = Bun.file(`${lib}/dist/.build-hash`)
// Sorted so the hash doesn't depend on filesystem order. Glob skips dotfiles (.DS_Store).
const files = ["package.json", "vite.config.ts", "tsconfig.json", "tsconfig.app.json", "tsconfig.node.json",
  ...new Glob("src/**/*").scanSync(lib)].sort()

const hasher = new CryptoHasher("sha256")
for (const file of files) hasher.update(file).update(await Bun.file(`${lib}/${file}`).bytes())
const hash = hasher.digest("hex")

if (!process.env.FORCE_DS_BUILD && (await stamp.exists()) && (await stamp.text()) === hash) {
  console.log("[design-system] up to date")
} else {
  console.log("[design-system] building...")
  await $`bun run build`.cwd(lib)
  await Bun.write(stamp, hash)
}
