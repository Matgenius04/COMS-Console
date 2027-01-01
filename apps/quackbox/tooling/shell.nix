{ inputs, ... }: {
  perSystem = { pkgs, lib, system, ... }: {
    devShells.quackbox = pkgs.mkShell {
      packages = with pkgs; [
        # node
        nodejs
        bun
        # regenerates bun.nix (the Nix build's lockfile) on `bun install`
        inputs.bun2nix.packages.${system}.default

        # rust
        cargo
        clippy
        rustc
        rustfmt
        rust-analyzer

        # tauri
        cargo-tauri

        # database migrations
        (diesel-cli.override {
          postgresqlSupport = false;
          mysqlSupport = false;
        })

        # native build deps
        pkg-config
      ]
      # Tauri on Linux renders through WebKitGTK (which brings in GTK and the rest
      # of its stack); macOS uses the system WKWebView.
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        webkitgtk_4_1
        librsvg
      ];
      # The Nix Apple SDK's DEVELOPER_DIR breaks the system's Xcode tools (git,
      # SetFile for the .dmg, debugserver). Nix's compiler works without it.
      shellHook = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
        unset DEVELOPER_DIR
      '';
      env = {
        RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
        # Scratch database for the diesel CLI, created in the folder you run it
        # from. The app always uses quackbox_local.db in the app data dir.
        DATABASE_URL = "diesel-dev.db";
      } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        # TLS support for WebKit.
        GIO_MODULE_DIR = "${pkgs.glib-networking}/lib/gio/modules/";
      };
    };
  };
}
