{
  description = "The Quack Ecosystem";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    naersk.url = "github:nix-community/naersk";
    # Pinned to a release: crane's main needs a newer jaq than our nixpkgs has.
    crane.url = "github:ipetkov/crane/v0.24.0";
    crane-tauri.url = "github:JPHutchins/crane-tauri";
    bun2nix = {
      url = "github:nix-community/bun2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-appimage = {
      url = "github:ralismark/nix-appimage";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {self, ...} @ inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (
    let
      tree = inputs.import-tree [ ./apps ./libs ./tooling ];
    in
    {
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      imports = tree.imports;
  } );
}
