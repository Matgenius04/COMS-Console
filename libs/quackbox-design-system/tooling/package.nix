# Builds the design system library (dist/) that the quackbox frontend imports.
{
  perSystem = { pkgs, lib, bunInstall, ... }: {
    packages.quackbox-design-system = pkgs.stdenvNoCC.mkDerivation {
      pname = "quackbox-design-system";
      version = (lib.importJSON ../package.json).version;

      src = lib.fileset.toSource {
        root = ../../..;
        fileset = lib.fileset.unions (bunInstall.lockfiles ++ [
          ../vite.config.ts
          ../tsconfig.json
          ../tsconfig.app.json
          ../tsconfig.node.json
          ../src
        ]);
      };

      inherit (bunInstall) nativeBuildInputs;

      configurePhase = ''
        runHook preConfigure
        ${bunInstall.script}
        runHook postConfigure
      '';

      buildPhase = ''
        runHook preBuild
        cd libs/quackbox-design-system
        bun run build
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        cp -a dist $out
        runHook postInstall
      '';
    };
  };
}
