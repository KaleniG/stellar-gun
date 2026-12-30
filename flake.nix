{
  description = "Stellar Gun (2003), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        stellar-gun = pkgs.callPackage ./package.nix { };
        default = stellar-gun;
      });

      overlays.default = final: _prev: {
        stellar-gun = final.callPackage ./package.nix { };
      };

      # programs.stellar-gun.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./stellar-gun} ${./make-zip}
          touch $out
        '';
      });
    };
}
