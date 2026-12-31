# COMS Console Monorepo

## Getting Started

See **[docs/DEVELOPER_SETUP.md](docs/DEVELOPER_SETUP.md)** for the full setup guide (macOS, Windows/WSL2, Linux).

In short: install Nix (flakes enabled) and direnv, then:

```bash
direnv allow                    # repo root: bun only
bun install                     # from the repo root, inside the Nix shell
cd apps/quackbox && direnv allow   # launcher shell: adds Tauri, Diesel, DATABASE_URL
cargo tauri dev                 # run the launcher
```

## Directory Structure

```text
.
|-- flake.nix
|-- package.json
|-- README.md
|-- tsconfig.json
|-- apps/
|   `-- quackbox/
|       |-- CONTRIBUTE.md
|       |-- index.html
|       |-- LICENSE
|       |-- package.json
|       |-- pnpm-lock.yaml
|       |-- README.md
|       |-- tsconfig.json
|       |-- vite.config.ts
|       |-- src/
|       |   |-- App.jsx
|       |   |-- index.css
|       |   |-- index.jsx
|       |   |-- README.md
|       |   |-- assets/
|       |   |   `-- videos/
|       |   |-- components/
|       |   |   |-- FilterModal.jsx
|       |   |   |-- Footer.jsx
|       |   |   |-- GameGallery.jsx
|       |   |   |-- GameInfoModal.jsx
|       |   |   |-- Navigation.jsx
|       |   |   `-- SearchModal.jsx
|       |   |-- context/
|       |   |   |-- contexts.jsx
|       |   |   |-- GamepadContext.jsx
|       |   |   |-- Keybinds.md
|       |   |   |-- NavigationContext.jsx
|       |   |   |-- PageContext.jsx
|       |   |   `-- ToastContext.jsx
|       |   |-- hooks/
|       |   |   `-- useModal.ts
|       |   |-- pages/
|       |   |   |-- ControllerConnectPage.jsx
|       |   |   |-- HomePage.jsx
|       |   |   `-- LandingPage.jsx
|       |   `-- styles/
|       |       |-- FilterModal.css
|       |       |-- Footer.css
|       |       |-- GameGallery.css
|       |       |-- GameInfoModal.css
|       |       |-- HomePage.css
|       |       |-- Navigation.css
|       |       `-- SearchModal.css
|       |-- src-tauri/
|       |   |-- backend-api.md
|       |   |-- build.rs
|       |   |-- Cargo.toml
|       |   |-- diesel.toml
|       |   |-- tauri.conf.json
|       |   |-- capabilities/
|       |   |   |-- desktop.json
|       |   |   `-- migrated.json
|       |   |-- gen/
|       |   |   `-- schemas/
|       |   |       `-- ...
|       |   |-- icons/
|       |   |-- migrations/
|       |   |   |-- 2025-02-21-043342_create_leaderboard/
|       |   |   |-- 2025-02-21-211725_create_users/
|       |   |   |-- 2025-02-21-211832_create_saves/
|       |   |   `-- 2025-02-21-213304_create_games/
|       |   |-- src/
|       |   |   |-- lib.rs
|       |   |   |-- main.rs
|       |   |   |-- db/
|       |   |   |-- frontend_api/
|       |   |   `-- game_dev_api/
|       |   |-- target/
|       |   |   |-- CACHEDIR.TAG
|       |   |   `-- debug/
|       |   `-- tests/
|       |       `-- integration_tests.rs
|       `-- tooling/
|           `-- shell.nix
|-- libs/
|   `-- quackbox-design-system/
|       |-- eslint.config.js
|       |-- LICENSE
|       |-- package.json
|       |-- README.md
|       |-- tsconfig.app.json
|       |-- tsconfig.json
|       |-- tsconfig.node.json
|       |-- vite.config.ts
|       |-- public/
|       |   `-- assets/
|       `-- src/
|           |-- global.d.ts
|           |-- index.ts
|           |-- components/
|           |   |-- Action Button/
|           |   |-- Alert/
|           |   |-- Button/
|           |   |-- Button Group/
|           |   |-- Caret/
|           |   |-- Carousel/
|           |   |-- Checkbox/
|           |   |-- Checkbox Group/
|           |   |-- Close Button/
|           |   |-- Container/
|           |   |-- Game/
|           |   |-- Icon/
|           |   |-- Icon Button/
|           |   |-- Keyboard/
|           |   |-- Link/
|           |   |-- Logo/
|           |   |-- Modal/
|           |   |-- Pill/
|           |   |-- Player Tile/
|           |   |-- PlayerContainer/
|           |   |-- Radio/
|           |   |-- Radio Group/
|           |   |-- Search/
|           |   |-- Table/
|           |   |-- Tabs/
|           |   |-- Toast/
|           |   `-- Typography/
|           |-- styles/
|           |   `-- globals.css
|           `-- types/
|               |-- base.ts
|               |-- index.ts
|               `-- types.ts
`-- tooling/
    `-- shell.nix
```

## Tooling Explanation

This project uses Nix for development environments and CI/CD, and Bun for JavaScript package and script management.

### Nix Commands

| Command | Description | Notes |
| --- | --- | --- |
| `nix develop .#quackbox` | Loads dependencies for working on the Quackbox launcher. | Automatically activates when working in `apps/quackbox` (if direnv is configured). |
| `nix develop .` | Loads the minimal repo-root shell (bun only). | Enough for `bun install` and the design-system library. |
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
