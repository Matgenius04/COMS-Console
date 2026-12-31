{
  perSystem = { pkgs, lib, ... }: {
    devShells.quackbox = pkgs.mkShell {
      # Scratch SQLite DB for the diesel CLI only (the app uses its own file in
      # the app data dir). It lives in cargo's already-ignored target/ dir.
      shellHook = ''
        _qb_target="$(git rev-parse --show-toplevel 2>/dev/null || pwd)/apps/quackbox/src-tauri/target"
        mkdir -p "$_qb_target"
        export DATABASE_URL="$_qb_target/diesel-dev.db"
        unset _qb_target
        # cargo runs subcommands from ~/.cargo/bin before PATH, so an old
        # `cargo install tauri-cli` would shadow this shell's Tauri v2 CLI.
        if [ -x "''${CARGO_HOME:-$HOME/.cargo}/bin/cargo-tauri" ]; then
          echo "warning: ''${CARGO_HOME:-$HOME/.cargo}/bin/cargo-tauri overrides the Nix Tauri CLI for 'cargo tauri'." >&2
          echo "         Remove it with 'cargo uninstall tauri-cli', or run 'cargo-tauri' directly." >&2
        fi
      '';
      packages = with pkgs; [
        # On macOS /usr/bin/git is an xcrun shim that breaks once the shell
        # points DEVELOPER_DIR at the Nix Apple SDK, so ship git ourselves.
        git

        # node
        nodejs
        bun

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
        openssl
      ]
      # Tauri on Linux renders through WebKitGTK; macOS uses the system WKWebView,
      # so the GTK/WebKit stack is only needed (and only builds) on Linux.
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        gobject-introspection
        at-spi2-atk
        atkmm
        cairo
        gdk-pixbuf
        glib
        glib-networking
        gtk3
        harfbuzz
        librsvg
        libsoup_3
        pango
        webkitgtk_4_1
      ]
      # Tauri's .dmg bundler calls SetFile, which ships with the Xcode Command
      # Line Tools. Inside the Nix shell DEVELOPER_DIR points at the Nix Apple
      # SDK, which lacks it, so route SetFile back to the system CLT.
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        (writeShellScriptBin "SetFile" ''
          if [ ! -x /Library/Developer/CommandLineTools/usr/bin/SetFile ]; then
            echo "SetFile needs the Xcode Command Line Tools: run xcode-select --install" >&2
            exit 1
          fi
          DEVELOPER_DIR=/Library/Developer/CommandLineTools exec /usr/bin/SetFile "$@"
        '')
      ];
      env = {
        RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
      } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        GIO_MODULE_DIR = "${pkgs.glib-networking}/lib/gio/modules/";
      };
    };
  };
}
