# Developer Setup

This guide gets you from a clean machine to a running QuackBox launcher. All
toolchains (Node, Bun, Rust, Tauri CLI, Diesel CLI, and the Linux GTK/WebKit
libraries) come from the repo's Nix flake, so the only things you
install yourself are **Nix** and **direnv**. The launcher stores its data in a
local SQLite file, so you don't need a database server.

| Platform | Nix install | Supported systems |
| --- | --- | --- |
| macOS (Apple Silicon) | Determinate Nix | `aarch64-darwin` |
| Windows | Nix inside WSL2 (Ubuntu) | `x86_64-linux` / `aarch64-linux` |
| Linux | Official Nix installer (multi-user) | `x86_64-linux` / `aarch64-linux` |

> Intel Macs (`x86_64-darwin`) are not in the flake's `systems` list.

---

## 1. Install Nix

Pick your platform, follow the linked guide to the end, then continue with
the extra step listed under it.

### macOS: Determinate Nix

1. Follow **[Get started with Determinate](https://docs.determinate.systems/getting-started/individuals)**
   and run the macOS package installer.
2. You can skip the guide's FlakeHub login (`determinate-nixd login`). This
   repo doesn't need it.
3. Flakes are already enabled with Determinate Nix, so there's nothing else to
   configure. Open a new terminal and check:

   ```bash
   nix --version
   ```

4. Install the Xcode Command Line Tools if you don't have them
   (`xcode-select --install`). The Nix shell provides the compilers, but
   building a release `.dmg` needs Apple's `SetFile` tool from the CLT.

### Windows: WSL2 + Nix

1. Follow **[Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install)**
   (`wsl --install` from an admin PowerShell, then reboot). This installs
   Ubuntu. Finish by creating your Linux user.
2. Make sure systemd is on in the distro. Current Ubuntu has it enabled by
   default. If `systemctl status` fails, follow
   **[Use systemd with WSL](https://learn.microsoft.com/en-us/windows/wsl/systemd)**.
3. **Inside the Ubuntu shell**, follow the **Windows (WSL2)** section of
   **[nixos.org/download](https://nixos.org/download/)** and use the
   multi-user (`--daemon`) install.
4. Then do the *Enable flakes* step below.
5. Clone and work on the repo inside the WSL filesystem (for example
   `~/code`), not under `/mnt/c`. Builds on `/mnt/c` are very slow. The
   launcher window opens on your Windows desktop through WSLg, which needs
   WSL2 (Windows 11, or Windows 10 with WSL from the Microsoft Store). Check
   with `wsl --version`.

Prefer NixOS to Ubuntu? Install
**[NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html)**
instead (`wsl --install --from-file nixos.wsl`), turn on flakes with
`nix.settings.experimental-features = [ "nix-command" "flakes" ];` in
`/etc/nixos/configuration.nix`, and skip steps 2 to 4. Windows on Arm gets the
`aarch64-linux` build, which CI also tests.

### Linux: official Nix installer

1. Follow the **Linux** section of **[nixos.org/download](https://nixos.org/download/)**
   and use the recommended multi-user (`--daemon`) install. It needs systemd
   and sudo.
2. Then do the *Enable flakes* step below.

### Enable flakes (WSL2 and Linux only)

The official installer doesn't enable flakes. Turn them on and restart the
daemon:

```bash
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
sudo systemctl restart nix-daemon
nix flake --help >/dev/null && echo "flakes OK"
```

---

## 2. Install direnv

direnv loads the right Nix shell automatically when you `cd` into the repo.
Each `.envrc` fetches nix-direnv on its own, so direnv itself is the only
thing to install. You can get it from Nix:

```bash
nix profile add nixpkgs#direnv
```

Then hook it into your shell
([docs](https://direnv.net/docs/hook.html)) and open a new terminal:

```bash
# zsh (macOS default)
echo 'eval "$(direnv hook zsh)"' >> ~/.zshrc
# bash (Ubuntu/WSL default)
echo 'eval "$(direnv hook bash)"' >> ~/.bashrc
```

If you'd rather not use direnv, run `nix develop .#quackbox` from the repo
root each time instead.

---

## 3. Clone and enter the dev shell

Contributions come from forks, so
[fork rit-coms/COMS-Console](https://github.com/rit-coms/COMS-Console/fork)
first and clone your fork. [CONTRIBUTING.md](../CONTRIBUTING.md) covers the
full workflow, including how to open a pull request.

```bash
git clone https://github.com/<your-username>/COMS-Console.git
cd COMS-Console
git remote add upstream https://github.com/rit-coms/COMS-Console.git
git fetch upstream
git switch --no-track -c <your-branch> upstream/dev/monorepo

direnv allow                 # root shell (bun + node)
cd apps/quackbox
direnv allow                 # launcher shell (adds Tauri, Diesel, DATABASE_URL)
cd ../..
```

The first load downloads the toolchain from the Nix binary cache and takes a
few minutes. After that it's cached. You need to run `direnv allow` again
whenever a `.envrc` changes, and `direnv reload` after a `tooling/*.nix` file
changes.

The two shells:

| Shell | Loaded by | Contains |
| --- | --- | --- |
| `default` | repo root `.envrc` | bun and node (node ships the npm that Storybook needs to start). Enough for `bun install` and the design-system library |
| `quackbox` | `apps/quackbox/.envrc` | node, bun, cargo/rustc/clippy/rustfmt/rust-analyzer, cargo-tauri, diesel-cli (SQLite), pkg-config (+ GTK/WebKit on Linux); exports `DATABASE_URL` for the diesel CLI |

**Use the `quackbox` shell for launcher work.** Run launcher commands from
`apps/quackbox` (or anywhere below it), or use `nix develop .#quackbox`. The
root shell has no Rust, so open `apps/quackbox` (not the repo root) in your
editor when you work on the launcher's Rust code, or rust-analyzer won't find
cargo.

### Graphics driver (Ubuntu, WSL2 and other non-NixOS Linux)

Skip this on macOS and NixOS. Apps built with Nix look for graphics drivers in
`/run/opengl-driver`, which only NixOS creates. Without it the launcher window
stays blank. Point it at Mesa once per machine, from the repo root:

```bash
mkdir -p ~/.local/state
nix build --inputs-from . nixpkgs#mesa --out-link ~/.local/state/opengl-driver
echo "L+ /run/opengl-driver - - - - $HOME/.local/state/opengl-driver" | sudo tee /etc/tmpfiles.d/opengl-driver.conf
sudo systemd-tmpfiles --create opengl-driver.conf
```

Mesa covers Intel and AMD GPUs. NVIDIA's proprietary driver is untested: Mesa
can't use it, so expect slow software rendering at best.

---

## 4. Install JS dependencies

From the repo root:

```bash
bun install
```

This installs everything for all workspaces (`apps/*`, `libs/*`) into one
`bun.lock`. Use bun for everything. Don't use npm: the workspace uses Bun's
`catalog:` protocol, which npm can't install.

---

## 5. Add game data

On startup the launcher reads a game list from its app data directory:

- macOS: `~/Library/Application Support/coms-console/games/`
- Linux/WSL: `~/.local/share/coms-console/games/`

At minimum, create `all-games.json` there:

```bash
# macOS
GAMES="$HOME/Library/Application Support/coms-console/games"
# Linux / WSL
# GAMES="$HOME/.local/share/coms-console/games"

mkdir -p "$GAMES"
echo '{ "games": [ { "title": "COMS-Snake-Game", "id": "1" } ] }' > "$GAMES/all-games.json"
```

Each game is a folder next to it with a `game-metadata.json` (title, author,
summary, release_date, multiplayer, genres, cover_image, exec) and the game's
files. If `all-games.json` is missing, the library shows up empty.

---

## 6. Run the launcher

```bash
cd apps/quackbox
cargo tauri dev
```

This starts Vite on `:5173`, then compiles and opens the Tauri app with hot
reload. Before Vite starts, it **builds the design system automatically** if
`libs/quackbox-design-system/dist` is missing or the library's sources have
changed. Otherwise it skips that step.

A healthy start prints:

```text
Pending migrations ran successfully
Server started successfully!!!
inserting game! ...
```

The window opens fullscreen. Quit with ⌘Q / Alt+F4.

---

### Where the data lives

The launcher keeps everything in a SQLite file in its app data directory:

- macOS: `~/Library/Application Support/coms-console/quackbox_local.db`
- Linux/WSL: `~/.local/share/coms-console/quackbox_local.db`

It creates the file and runs all migrations on startup, so there is no
database setup step. To start from scratch, quit the app and delete
`quackbox_local.db`. Launchers from before the 2026 schema used `local.db` in
the same folder; the current launcher ignores that file and leaves it alone.

`cargo tauri dev` (and the VS Code debug configs) use this same file: the path
is fixed in `main.rs`, so dev runs apply migrations and save data there too.
The `diesel-dev.db` file under `src-tauri/` is only for the diesel CLI
(see [Database migrations](#database-migrations-diesel-appsquackboxsrc-tauri)); the app never reads it.

### Run and debug from VS Code

1. Install the [direnv](https://marketplace.visualstudio.com/items?itemName=mkhl.direnv)
   and [CodeLLDB](https://marketplace.visualstudio.com/items?itemName=vadimcn.vscode-lldb)
   extensions.
2. Open the `apps/quackbox` folder in VS Code. That's where its `.vscode/`
   configs live. Allow direnv when VS Code asks, so it picks up the Nix tools.
3. In **Run and Debug** (⇧⌘D / Ctrl+Shift+D), pick a config and press ▶:
   - **Tauri Development Debug** starts Vite (`ui:dev`), builds a debug binary
     and opens the app with hot reload.
   - **Tauri Production Debug** builds the UI (`ui:build`), then a release
     binary with the UI embedded.

On macOS, the debugger needs `debugserver` from the Xcode Command Line Tools.
`.vscode/settings.json` points CodeLLDB at them, because the Nix shell's
`DEVELOPER_DIR` doesn't have it.

---

## Build and run with Nix (no dev shell needed)

From anywhere in the repo:

```bash
nix build        # release build of the whole app -> ./result
nix run          # build if needed, then launch the app
```

`nix build` compiles everything inside the Nix sandbox: the bun dependencies
from `bun.lock`, the design system, the Vite frontend, and the Tauri app (Rust
via [crane-tauri](https://github.com/JPHutchins/crane-tauri), which caches the
Cargo dependency build so source edits only rebuild the app crate). The result
is the `.app` bundle on macOS (`result/Applications/`) and the binary, desktop
entry and icons on Linux. On Windows, run both inside WSL: it is the same Linux
build, and the window shows on the Windows desktop through WSLg. Outside NixOS,
`nix run` needs the *Graphics driver* part of step 3.

Single pieces build on their own too:

| Command | Output |
| --- | --- |
| `nix build .#quackbox-design-system` | the design system's `dist/` |
| `nix build .#quackbox-frontend` | the frontend's `dist/` |
| `nix build .#quackbox` | the app (same as `nix build`) |
| `nix build .#quackbox-release` | macOS only: a self-contained `.app.zip` for people without Nix |
| `nix flake check` | the app plus `cargo clippy` |

CI runs these too. The `Nix build` workflow runs `nix build` and
`nix flake check` on x86_64 Linux, arm64 Linux and macOS, plus a `nix run`
smoke test on Linux, which fails if the window is blank and attaches a
screenshot to the run. The
`Release` workflow runs on pushes to `main` and `release/*` (or by hand from
the Actions tab): it builds the macOS `.#quackbox-release` and attaches it to a
draft GitHub release named `quackbox-v<version>`, using the version
in `tauri.conf.json`. Publish the draft by hand; bump the version for the next
one.

**JS dependencies in Nix** come from `bun.nix` at the repo root, which
[bun2nix](https://github.com/nix-community/bun2nix) generates from `bun.lock`:
each package's URL and hash, so Nix can fetch them in the sandbox. Running
`bun install` inside the dev shell regenerates it (the root `postinstall`
script), and outside the dev shell that step is skipped. Commit `bun.nix`
together with `bun.lock`. To regenerate it by hand, run `bun2nix -o bun.nix`
from the repo root in the dev shell. CI fails if it is out of date.

---

## Bun command reference

Run these from the repo root with `--filter`, or from the package directory
without it. The output is the same.

### Whole repo

| Command | What it does |
| --- | --- |
| `bun install` | Install dependencies for every workspace |
| `bun pm ls` | List installed packages |

### Launcher (`apps/quackbox`)

| From the repo root | From `apps/quackbox` | What it does |
| --- | --- | --- |
| `bun run --filter quackbox tauri dev` | `bun run tauri dev` (or `cargo tauri dev`) | Run the full desktop app with hot reload |
| `bun run --filter quackbox tauri build` | `bun run tauri build` | Release build and installers (`src-tauri/target/release/bundle/`) |
| `bun run --filter quackbox tauri build --debug --no-bundle` | `bun run tauri build --debug --no-bundle` | Quick local binary, no installers |
| `bun run --filter quackbox dev` | `bun run dev` | Frontend only in a browser at `localhost:5173` (Tauri APIs unavailable) |
| `bun run --filter quackbox build` | `bun run build` | Build the frontend into `dist/` |
| `bun run --filter quackbox design-system` | `bun run design-system` | Build the design system if needed (`FORCE_DS_BUILD=1` to force) |
| n/a | `bun run cargo <args>` | Run cargo inside `src-tauri`, for example `bun run cargo check`, `bun run cargo clippy`, `bun run cargo doc --open` |

### Design system (`libs/quackbox-design-system`)

| From the repo root | From `libs/quackbox-design-system` | What it does |
| --- | --- | --- |
| `bun run --filter @coms-console/quackbox-design-system build` | `bun run build` | Build the library into `dist/` |
| `bun run --filter @coms-console/quackbox-design-system build:if-changed` | `bun run build:if-changed` | Build only if `dist/` is missing or the sources changed (`FORCE_DS_BUILD=1` to force). The launcher's `dev` and `build` run this first |
| `bun run --filter @coms-console/quackbox-design-system dev` | `bun run dev` | Vite dev server for the library |
| `bun run --filter @coms-console/quackbox-design-system lint` | `bun run lint` | ESLint |
| `bun run --filter @coms-console/quackbox-design-system storybook` | `bun run storybook` | Storybook on `localhost:6006` |
| `bun run --filter @coms-console/quackbox-design-system build-storybook` | `bun run build-storybook` | Static Storybook build |

`libs/quackbox-design-system` has no `.envrc` of its own, so direnv gives it the
repo-root shell (bun + node), which is all these commands need. Building the
library by hand clears `dist/`, so the launcher's next `dev` or `build` rebuilds
it once more before skipping again.

### Database migrations (Diesel, `apps/quackbox/src-tauri`)

The `quackbox` shell sets `DATABASE_URL` to a scratch SQLite file,
`diesel-dev.db` (git-ignored), in the folder you run diesel from. It is used
only by the diesel CLI. The app always uses its own `quackbox_local.db`. Delete `diesel-dev.db` at any time to
start over.

```bash
cd apps/quackbox/src-tauri
diesel migration generate <name>   # new migration in migrations/
diesel migration run               # apply pending migrations
diesel migration revert            # roll back the latest
diesel migration redo              # roll back and re-apply the latest
diesel migration list              # show applied / pending
```

`diesel.toml` sets `[print_schema] file = "src/db/schema.rs"`, so **every
`run`, `revert` and `redo` regenerates `src/db/schema.rs`** from the live
database (here, `diesel-dev.db`). You don't need to run `diesel print-schema` yourself. Check
`git diff src/db/schema.rs` before committing. Never commit after
`diesel migration revert --all`: it leaves `schema.rs` empty. Run
`diesel migration run` again to restore it.

---

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `direnv: error .envrc is blocked` | Run `direnv allow` in that directory |
| `cargo tauri` fails with `Additional properties are not allowed ('devUrl', 'frontendDist' …)` | An old Tauri v1 CLI in `~/.cargo/bin` is shadowing the shell's v2 one (cargo looks there first). Run `cargo uninstall tauri-cli`, or call `cargo-tauri` directly. |
| `Failed to resolve entry for package "@coms-console/quackbox-design-system"` | Run `bun run design-system` (or `FORCE_DS_BUILD=1 bun run design-system`) |
| `all-games.json not found` in the logs, empty library | Do step 5 |
| `diesel: … DATABASE_URL must be set` | Run diesel from inside the `quackbox` shell (`cd apps/quackbox`, direnv) |
| `error: experimental Nix feature 'nix-command' is disabled` | Do *Enable flakes* in step 1 |
| `tauri build` can't find `SetFile` (macOS) | Run `xcode-select --install` |
| Blank launcher window and `Could not create default EGL display` in the logs (Linux) | Do the *Graphics driver* part of step 3 |
| VS Code: `could not find debugserver` (macOS) | Run `xcode-select --install`, then reload the VS Code window |
| Blank launcher window under WSLg without that error (Windows) | Try `WEBKIT_DISABLE_COMPOSITING_MODE=1 nix run`, then `WEBKIT_DISABLE_DMABUF_RENDERER=1` |
| `bun run …` says `bun: command not found` | You're outside the Nix shell. `cd` into the repo (direnv) or run `nix develop .#quackbox` |

## Known issues

- The game API's `GET /api/v1/leaderboard` is not implemented yet.
- `DATABASE_URL` only affects the diesel CLI. The app's database path is
  fixed to `<app data dir>/quackbox_local.db` in `src-tauri/src/main.rs`.
