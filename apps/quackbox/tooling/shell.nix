{
  perSystem = { pkgs, lib, ... }: {
    devShells.quackbox = pkgs.mkShell {
      packages = with pkgs; [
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

        # native build deps
        pkg-config
        openssl

        # database
        postgresql
        libpq
        (diesel-cli.override {
          sqliteSupport = false;
          mysqlSupport = false;
        })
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
        LD_LIBRARY_PATH = "${pkgs.postgresql.lib}/lib";
      };
    };
  };
}
