{ inputs, ... }: {
  perSystem = { pkgs, system, ... }: {
    # Repo-root shell: only what the JS workspace needs (bun install, the
    # design-system library). Launcher tooling (Rust, Tauri, Diesel, GTK) lives
    # in the `quackbox` shell in apps/quackbox. mkShellNoCC skips the C
    # toolchain, so on macOS it doesn't point DEVELOPER_DIR at the Nix SDK and
    # the system git keeps working.
    devShells.default = pkgs.mkShellNoCC {
      packages = [
        pkgs.bun
        # Storybook looks for npm/pnpm/yarn on PATH and refuses to start
        # without one, so keep nodejs (which ships npm) here too.
        pkgs.nodejs
        # regenerates bun.nix (the Nix build's lockfile) on `bun install`
        inputs.bun2nix.packages.${system}.default
      ];
    };
  };
}
