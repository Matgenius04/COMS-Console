# JS dependencies for the Nix builds, via bun2nix.
#
# bun.nix (repo root) lists every package in bun.lock with its registry URL and
# hash, so Nix fetches each tarball on its own and no hand-kept hash is needed.
# bun2nix's hook then builds bun's package cache from those and runs a normal
# `bun install` in the sandbox, with no network.
#
# bun.nix is generated: `bun install` in the dev shell regenerates it (root
# package.json postinstall), or run `bun2nix -o bun.nix` from the repo root.
# Commit it together with bun.lock.
{ inputs, ... }: {
  perSystem = { pkgs, lib, system, ... }:
  let
    bun2nix = inputs.bun2nix.packages.${system}.default;

    bunDeps = bun2nix.fetchBunDeps {
      bunNix = ../bun.nix;
    };
  in {
    # What a JS build needs to `bun install` the workspace: its src must be the
    # repo root and include `lockfiles`; spread `attrs` into the derivation.
    # node_modules is in place once the build phase starts.
    _module.args.bunInstall = {
      # The files `bun install` reads.
      lockfiles = [
        ../package.json
        ../bun.lock
        ../apps/quackbox/package.json
        ../libs/quackbox-design-system/package.json
      ];
      nativeBuildInputs = [ bun2nix.hook ];
      attrs = {
        inherit bunDeps;
        # The workspace's install scripts (bun2nix's own postinstall) aren't
        # needed to build; our derivations write their own build and install.
        dontRunLifecycleScripts = true;
        dontUseBunBuild = true;
        dontUseBunCheck = true;
        dontUseBunInstall = true;
      };
    };

    packages.bun-deps = bunDeps;
  };
}
