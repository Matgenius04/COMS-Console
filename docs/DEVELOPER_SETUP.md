# Developer Setup

This guide gets you from a clean machine to a running QuackBox launcher. All
toolchains (Node, Bun, Rust, Tauri CLI, Diesel CLI, Postgres client, and the
Linux GTK/WebKit libraries) come from the repo's Nix flake, so the only things
you install yourself are **Nix**, **direnv**, and a **Docker runtime** for the
database.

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
   launcher window opens on your Windows desktop through WSLg.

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

## 3. Install a Docker runtime

The launcher needs Postgres, and `bun run db` runs it in a container.

- **macOS:** [Colima](https://github.com/abiosoft/colima)
  (`nix profile add nixpkgs#colima nixpkgs#docker`, then `colima start`),
  [OrbStack](https://orbstack.dev/), or
  [Docker Desktop](https://www.docker.com/products/docker-desktop/).
- **Windows:** [Docker Desktop](https://docs.docker.com/desktop/features/wsl/)
  with WSL2 integration enabled for your Ubuntu distro.
- **Linux:** [Docker Engine](https://docs.docker.com/engine/install/). Add
  yourself to the `docker` group so you don't need `sudo`.

Check that it works: `docker info`.

---

## 4. Clone and enter the dev shell

```bash
git clone https://github.com/Matgenius04/COMS-Console.git
cd COMS-Console
git checkout dev/monorepo

direnv allow                 # root shell (JS + Rust basics)
cd apps/quackbox
direnv allow                 # launcher shell (adds Tauri, Diesel, Postgres, DATABASE_URL)
cd ../..
```

The first load downloads the toolchain from the Nix binary cache and takes a
few minutes. After that it's cached. You need to run `direnv allow` again
whenever a `.envrc` changes.

The two shells:

| Shell | Loaded by | Contains |
| --- | --- | --- |
| `default` | repo root `.envrc` | node, bun, cargo/rustc/clippy/rustfmt/rust-analyzer, pkg-config, openssl (+ GTK/WebKit on Linux) |
| `quackbox` | `apps/quackbox/.envrc` | everything above + cargo-tauri, diesel-cli, postgresql, libpq; exports `DATABASE_URL` |

**Use the `quackbox` shell for launcher work.** Run launcher commands from
`apps/quackbox` (or anywhere below it), or use `nix develop .#quackbox`.

---

## 5. Install JS dependencies

From the repo root:

```bash
bun install
```

This installs everything for all workspaces (`apps/*`, `libs/*`) into one
`bun.lock`. Use bun for everything. Don't use npm: the workspace uses Bun's
`catalog:` protocol, which npm can't install.

---

## 6. Start the database

```bash
cd apps/quackbox
bun run db up
```

This starts a `postgres:17` container named `quackbox-db` that matches the
URL hardcoded in the backend:

```text
postgresql://postgres:password@localhost:5432/quackbox-db
```

Data is kept in the `quackbox-db-data` Docker volume. The app runs its
migrations on startup, so you don't need to do anything else to the database.

| Command | What it does |
| --- | --- |
| `bun run db up` | Create/start the container and wait until it accepts connections |
| `bun run db down` | Stop it (data kept) |
| `bun run db reset` | Delete the container **and its data**, then start fresh |
| `bun run db psql` | Open a `psql` shell in the database |
| `bun run db logs` | Follow the Postgres logs |
| `bun run db status` | `running` / `stopped` / `not created` |

Port 5432 must be free. Stop any local Postgres first.

---

## 7. Add game data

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

## 8. Run the launcher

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
| `bun run --filter quackbox db up` | `bun run db up` | Start Postgres (see step 6 for all subcommands) |
| n/a | `bun run cargo <args>` | Run cargo inside `src-tauri`, for example `bun run cargo check`, `bun run cargo clippy`, `bun run cargo doc --open` |

### Design system (`libs/quackbox-design-system`)

| From the repo root | What it does |
| --- | --- |
| `bun run --filter @coms-console/quackbox-design-system build` | Build the library into `dist/` |
| `bun run --filter @coms-console/quackbox-design-system dev` | Vite dev server for the library |
| `bun run --filter @coms-console/quackbox-design-system lint` | ESLint |
| `bun run --filter @coms-console/quackbox-design-system storybook` | Storybook on `localhost:6006` |
| `bun run --filter @coms-console/quackbox-design-system build-storybook` | Static Storybook build |

### Database migrations (Diesel, `apps/quackbox/src-tauri`)

`DATABASE_URL` is set by the `quackbox` shell, and the database must be up.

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
database. You don't need to run `diesel print-schema` yourself. Check
`git diff src/db/schema.rs` before committing. Never commit after
`diesel migration revert --all`: it leaves `schema.rs` empty. Run
`diesel migration run` again to restore it.

---

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `direnv: error .envrc is blocked` | Run `direnv allow` in that directory |
| `Failed to connect to database at postgresql://…` | Run `bun run db up`. Check `docker info` and that port 5432 is free |
| `Docker is installed but the daemon isn't running` | Start Colima/OrbStack/Docker Desktop (`colima start`) |
| `Failed to resolve entry for package "@coms-console/quackbox-design-system"` | Run `bun run design-system` (or `FORCE_DS_BUILD=1 bun run design-system`) |
| `all-games.json not found` in the logs, empty library | Do step 7 |
| `error: experimental Nix feature 'nix-command' is disabled` | Do *Enable flakes* in step 1 |
| `tauri build` fails with `SetFile needs the Xcode Command Line Tools` (macOS) | Run `xcode-select --install` |
| `bun run …` says `bun: command not found` | You're outside the Nix shell. `cd` into the repo (direnv) or run `nix develop .#quackbox` |

## Known issues

- `build-storybook` currently fails (`Missing "./internal/theming" specifier`)
  because the design system mixes Storybook 8 and 10 packages.
- The game API's `GET /api/v1/leaderboard` is not implemented yet.
- The database URL is hardcoded in `src-tauri/src/main.rs`. Changing
  `DATABASE_URL` only affects Diesel and tests, not the app.
- The GitHub workflows still point at the pre-monorepo layout.
