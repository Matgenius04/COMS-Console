{ inputs, ... }: {
  perSystem = { pkgs, lib, system, ... }: {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        # On macOS /usr/bin/git is an xcrun shim that breaks once the shell
        # points DEVELOPER_DIR at the Nix Apple SDK, so ship git ourselves.
        git

        # node
        nodejs
        bun
        # regenerates bun.nix (the Nix build's lockfile) on `bun install`
        inputs.bun2nix.packages.${system}.default

        # rust
        cargo
        rustc
        rustfmt
        clippy
        rust-analyzer

        pkg-config
        openssl
      ]
      # Tauri on Linux renders through WebKitGTK; macOS uses the system WKWebView,
      # so the GTK/WebKit stack is only needed (and only builds) on Linux.
      ++ lib.optionals stdenv.hostPlatform.isLinux [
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
      env.RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
    };
  };
}
