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
