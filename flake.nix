{
  description = "Chimera's core userland, based on FreeBSD";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
    in
    {
      overlays.default = final: _: {
        chimerautils = final.callPackage ./package.nix { };

        # complete userland for finix
        chimera-userland = final.buildEnv {
          name = "chimera-userland";
          paths = with final; [
            (lib.hiPrio chimerautils)
            gavin-bc libarchive xz bzip2 zstd
          ];
          postBuild = ''
            ln -s bsdtar $out/bin/tar
            ln -s bsdcpio $out/bin/cpio
            ln -s bsdunzip $out/bin/unzip
          '';
        };
      };

      packages.${system} = {
        inherit (pkgs) chimerautils chimera-userland;
        default = pkgs.chimera-userland;
      };
    };
}
