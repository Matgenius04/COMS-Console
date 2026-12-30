# The macOS download for people without Nix: `nix build .#quackbox-release`
# gives coms-console-launcher_<version>_<system>.app.zip, the .app with its
# non-system libraries copied into Contents/Frameworks and re-signed ad hoc.
# The Release workflow attaches it to a draft GitHub release.
#
# Linux has no release file: every Linux target runs Nix and gets the app
# from the flake (`nix run`, or a NixOS config for the cabinets).
{
  perSystem = { pkgs, lib, system, self', ... }:
    let
      app = self'.packages.quackbox;
      tauriConf = lib.importJSON ../src-tauri/tauri.conf.json;
      appName = tauriConf.productName;
      binaryName = tauriConf.mainBinaryName;
      fileBase = "${appName}_${tauriConf.version}_${system}";

      # Signing an .app bundle needs Apple's codesign (sigtool only signs plain
      # Mach-O files), so the build uses the system one. That works with Nix's
      # macOS default of sandbox = false. The bundle is signed
      # ad hoc: there is no Developer ID, so Gatekeeper still asks the first
      # time it opens.
      systemCodesign = pkgs.writeShellScriptBin "codesign" ''
        if [ ! -x /usr/bin/codesign ]; then
          echo "release: /usr/bin/codesign is not reachable (is the Nix sandbox on?)" >&2
          exit 1
        fi
        exec /usr/bin/codesign "$@"
      '';

      macosZip = pkgs.stdenv.mkDerivation {
        pname = "quackbox-release";
        inherit (tauriConf) version;
        dontUnpack = true;
        nativeBuildInputs = [ pkgs.macdylibbundler systemCodesign pkgs.zip ];
        buildPhase = ''
          runHook preBuild
          bundle="${appName}.app"
          cp -R ${app}/Applications/"$bundle" .
          chmod -R u+w "$bundle"
          dylibbundler -cd -of -b \
            -x "$bundle/Contents/MacOS/${binaryName}" \
            -d "$bundle/Contents/Frameworks" \
            -p @executable_path/../Frameworks/
          codesign --force --deep --sign - "$bundle"
          codesign --verify --deep --strict "$bundle"
          if otool -L "$bundle"/Contents/MacOS/* "$bundle"/Contents/Frameworks/* 2>/dev/null | grep -q /nix/store; then
            echo "release: the bundle still references /nix/store" >&2
            exit 1
          fi
          runHook postBuild
        '';
        installPhase = ''
          runHook preInstall
          mkdir -p $out
          zip -qry "$out/${fileBase}.app.zip" "${appName}.app"
          runHook postInstall
        '';
      };

    in
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        quackbox-release = macosZip;
      };
    };
}
