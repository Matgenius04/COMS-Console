# `nix build` / `nix run` for the QuackBox launcher.
#
#   nix build .#quackbox-frontend   the Vite frontend (dist/)
#   nix build                       the Tauri app, frontend embedded
#   nix run                         build and launch the app
#
# The Rust side goes through crane-tauri, which caches the Cargo dependency
# build separately so source edits only rebuild the app crate.
{ inputs, ... }: {
  perSystem = { pkgs, lib, self', bunInstall, graphicsFallback, ... }:
    let
      tauriConf = lib.importJSON ../src-tauri/tauri.conf.json;
      binaryName = tauriConf.mainBinaryName;

      frontend = pkgs.stdenvNoCC.mkDerivation (bunInstall.attrs // {
        pname = "quackbox-frontend";
        inherit (tauriConf) version;

        src = lib.fileset.toSource {
          root = ../../..;
          fileset = lib.fileset.unions (bunInstall.lockfiles ++ [
            ../index.html
            ../vite.config.ts
            ../tsconfig.json
            ../src
          ]);
        };

        inherit (bunInstall) nativeBuildInputs;

        configurePhase = ''
          runHook preConfigure
          cp -a ${self'.packages.quackbox-design-system} libs/quackbox-design-system/dist
          runHook postConfigure
        '';

        # Calls vite directly: the `build` script's design system step is
        # already done by the quackbox-design-system package above.
        buildPhase = ''
          runHook preBuild
          cd apps/quackbox
          bun run vite build
          runHook postBuild
        '';

        installPhase = ''
          runHook preInstall
          cp -a dist $out
          runHook postInstall
        '';
      });

      craneLib = inputs.crane.mkLib pkgs;

      tauri = inputs.crane-tauri.lib.buildTauriApp { inherit pkgs craneLib; } {
        pname = "quackbox";
        inherit (tauriConf) version;
        inherit frontend binaryName;
        src = ./..;
        # diesel_migrations embeds these at compile time.
        extraFileset = ../src-tauri/migrations;
        # diesel uses SQLite, and libsqlite3-sys builds its bundled copy, so no
        # system database library is needed.
        craneArgs = {
          # The crate's tests need a live database; `nix build` only compiles.
          doCheck = false;
          # src-tauri/.cargo/config.toml sets a cross linker for Raspberry Pi
          # builds (aarch64-linux-gnu-gcc). Building natively on aarch64-linux
          # uses the stdenv compiler instead.
          CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER = "cc";
        };
      };

      # On Linux the wrapped app sets up GTK/WebKit's runtime lookups; on macOS
      # it is the plain .app bundle.
      app = tauri.wrappedApp.overrideAttrs (old: {
        meta = (old.meta or { }) // { mainProgram = binaryName; };
      } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeShellWrapper ];
        # A second, shell wrapper, because the driver check has to happen at launch.
        postFixup = (old.postFixup or "") + ''
          wrapProgramShell "$out/bin/${binaryName}" --run ". ${graphicsFallback}"
        '';
      });

      # Launch the binary inside the .app on macOS so the bundle's Info.plist
      # and resources apply, and the wrapped binary on Linux.
      program =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "${app}/Applications/${tauriConf.productName}.app/Contents/MacOS/${binaryName}"
        else "${app}/bin/${binaryName}";
    in
    {
      packages = {
        quackbox-frontend = frontend;
        quackbox = app;
        default = app;
      };

      apps = {
        quackbox = { type = "app"; inherit program; };
        default = { type = "app"; inherit program; };
      };

      checks.quackbox-clippy = craneLib.cargoClippy (tauri.commonArgs // {
        cargoArtifacts = tauri.cargoArtifacts;
        TAURI_CONFIG = tauri.tauriConfig;
      });
    };
}
