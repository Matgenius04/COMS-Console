# COMS Console Monorepo

## Getting Started

See **[docs/DEVELOPER_SETUP.md](docs/DEVELOPER_SETUP.md)** for the full setup guide (macOS, Windows/WSL2, Linux).

In short: install Nix (flakes enabled) and direnv, then:

```bash
direnv allow                    # repo root: bun + node
bun install                     # from the repo root, inside the Nix shell
cd apps/quackbox && direnv allow   # launcher shell: adds Tauri, Diesel, DATABASE_URL
cargo tauri dev                 # run the launcher
```

## Contributing

Contributions come from forks: fork [rit-coms/COMS-Console](https://github.com/rit-coms/COMS-Console), push to a feature branch on your fork, and open a pull request against `dev/monorepo`. See **[CONTRIBUTING.md](CONTRIBUTING.md)** for the steps.

## Directory Structure

```text
.
|-- flake.nix                  Nix flake: collects every shell.nix below
|-- package.json               Bun workspace root (apps/*, libs/*) and shared version catalog
|-- tooling/shell.nix          Repo-root dev shell (bun + node)
|-- docs/                      Developer setup guide
|-- apps/
|   `-- quackbox/              Desktop launcher (Tauri)
|       |-- src/               React frontend
|       |-- src-tauri/         Rust backend: app, game API, Diesel migrations
|       |-- tooling/shell.nix  Launcher dev shell (Rust, Tauri, Diesel)
|       `-- .vscode/           Run/debug configs for the launcher
`-- libs/
    `-- quackbox-design-system/  Shared React component library used by the launcher
        `-- scripts/             build-if-changed.mjs: rebuilds dist/ only when sources change
```

## Tooling Explanation

This project uses Nix for development environments and CI/CD, and Bun for JavaScript package and script management.

### Nix Commands

| Command | Description | Notes |
| --- | --- | --- |
| `nix develop .#quackbox` | Loads dependencies for working on the Quackbox launcher. | Automatically activates when working in `apps/quackbox` (if direnv is configured). |
| `nix develop .` | Loads the minimal repo-root shell (bun + node). | Enough for `bun install` and the design-system library. |
| `nix test` | Runs Nix-based tests. | WIP |
| `nix build` | Builds using Nix definitions. | WIP |

### Bun Commands

| Command | Description |
| --- | --- |
| `bun install` | Installs dependencies for all projects in the monorepo. |
| `bun run --filter quackbox tauri dev` | Runs the Quackbox launcher (Tauri + frontend). Builds the design system first if needed. |
| `bun run --filter quackbox dev` | Runs only the Quackbox frontend. |
| `bun run --filter quackbox design-system` | Builds the design system if it is missing or changed. |
| `bun run --filter @coms-console/quackbox-design-system storybook` | Runs Storybook for the design system. |
| `bun run --filter @coms-console/quackbox-design-system build` | Builds the design system package. |

See [docs/DEVELOPER_SETUP.md](docs/DEVELOPER_SETUP.md#bun-command-reference) for the full list.
