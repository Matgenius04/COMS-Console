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
      bundle = "${tauriConf.productName}.app";
    in
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        quackbox-release = pkgs.stdenv.mkDerivation {
          pname = "quackbox-release";
          inherit (tauriConf) version;
          dontUnpack = true;
          nativeBuildInputs = [ pkgs.macdylibbundler pkgs.zip ];
          # Signing an .app needs Apple's own codesign, which the build can reach
          # because Nix's sandbox is off by default on macOS. The signature is ad
          # hoc (no Developer ID), so Gatekeeper still asks on first launch.
          buildPhase = ''
            runHook preBuild
            # dylibbundler runs codesign from PATH itself
            export PATH="$PATH:/usr/bin"
            cp -R ${app}/Applications/${bundle} .
            chmod -R u+w ${bundle}
            dylibbundler -cd -of -b \
              -x ${bundle}/Contents/MacOS/${tauriConf.mainBinaryName} \
              -d ${bundle}/Contents/Frameworks \
              -p @executable_path/../Frameworks/
            /usr/bin/codesign --force --deep --sign - ${bundle}
            /usr/bin/codesign --verify --deep --strict ${bundle}
            if otool -L ${bundle}/Contents/MacOS/* ${bundle}/Contents/Frameworks/* | grep /nix/store; then
              echo "release: the bundle still references /nix/store" >&2
              exit 1
            fi
            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall
            mkdir -p $out
            zip -qry "$out/${tauriConf.productName}_${tauriConf.version}_${system}.app.zip" ${bundle}
            runHook postInstall
          '';
        };
      };
    };
}
