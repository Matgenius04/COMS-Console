# JS dependencies for the Nix builds.
#
# bun-cache is a fixed-output derivation holding bun's package cache: every
# package in bun.lock, downloaded and unpacked. The JS builds then run a normal
# `bun install` against that cache inside the sandbox, with no network.
#
# The cache (not node_modules) is pinned because it only depends on bun.lock:
# a node_modules tree from bun's linker came out differently from one CI run
# to the next. The cache still holds only the optional native packages
# (rollup, esbuild, ...) for the platform it runs on, so each system has its
# own hash. When bun.lock changes, the build fails with the new hash for your
# system: paste it into outputHashes below. The `Nix build` CI workflow prints
# the hashes for the other systems.
{
  perSystem = { pkgs, lib, config, system, ... }:
  let
    outputHashes = {
      aarch64-darwin = "sha256-IxBDpNI6eH5AWGwhqpSJFnd4hxb96eIoNBNzhMwKVkM=";
      x86_64-linux = "sha256-3/7VX250GpA0iwSkvb31901RNVFivv6qUuhwxF4eLW4=";
      aarch64-linux = "sha256-k6zC2nsND9OTWSLkEA0/QddNbsIerSAtRzx5k2GtX/0=";
    };

    # The files `bun install` reads.
    lockfiles = [
      ../package.json
      ../bun.lock
      ../apps/quackbox/package.json
      ../libs/quackbox-design-system/package.json
    ];
  in {
    # Shell snippet for JS builds whose src is the repo root (with lockfiles
    # included): installs the workspace's node_modules from bun-cache.
    _module.args.bunInstall = {
      inherit lockfiles;
      nativeBuildInputs = [ pkgs.bun pkgs.writableTmpDirAsHomeHook ];
      script = ''
        export BUN_INSTALL_CACHE_DIR=$TMPDIR/bun-cache
        cp -r ${config.packages.bun-cache} "$BUN_INSTALL_CACHE_DIR"
        chmod -R u+w "$BUN_INSTALL_CACHE_DIR"
        bun install --frozen-lockfile --ignore-scripts --no-progress

        # Package bins start with `#!/usr/bin/env node`, and the Linux sandbox
        # has no /usr/bin/env. Point them at bun, standing in for node.
        mkdir -p "$TMPDIR/bun-as-node"
        ln -s "$(command -v bun)" "$TMPDIR/bun-as-node/node"
        export PATH="$TMPDIR/bun-as-node:$PATH"
        patchShebangs --build node_modules apps/*/node_modules libs/*/node_modules >/dev/null
      '';
    };

    packages.bun-cache = pkgs.stdenvNoCC.mkDerivation {
      pname = "coms-console-bun-cache";
      version = "0";

      src = lib.fileset.toSource {
        root = ../.;
        fileset = lib.fileset.unions lockfiles;
      };

      nativeBuildInputs = [ pkgs.bun pkgs.writableTmpDirAsHomeHook ];

      dontConfigure = true;
      dontFixup = true;

      buildPhase = ''
        runHook preBuild
        export BUN_INSTALL_CACHE_DIR=$out
        bun install --frozen-lockfile --ignore-scripts --no-progress
        runHook postBuild
      '';

      # Keep only the unpacked `name@version@@@N` package dirs. bun also leaves
      # `name/version` alias links (absolute paths into the cache) and temp
      # files, which would make the hash depend on the build directory.
      installPhase = ''
        runHook preInstall
        find $out -type l -lname "$out/*" -delete
        find $out -mindepth 1 -maxdepth 1 -type f -delete
        find $out -mindepth 1 -maxdepth 1 -name '.*' -prune -exec rm -rf {} +
        find $out -mindepth 1 -maxdepth 2 -type d -empty -delete
        runHook postInstall
      '';

      outputHashMode = "recursive";
      outputHashAlgo = "sha256";
      outputHash = outputHashes.${system};
    };
  };
}
