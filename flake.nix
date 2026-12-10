{
  description = "DuckLocal, packaged from the official Linux release";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      ducklocal = pkgs.callPackage ./nix/package.nix { };
    in
    {
      packages.${system} = {
        inherit ducklocal;
        default = ducklocal;
      };
      apps.${system}.default = {
        type = "app";
        program = "${ducklocal}/bin/ducklocal";
      };
    };
}
