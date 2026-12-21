{
  inputs,
  system,
  ...
}: let
  overlay-unstable = final: _: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
      overlays = [
         inputs.niri.overlays.niri
      ];
    };
  };

  override-nur = pkgs:
    import inputs.nur {
      inherit pkgs;
      nurpkgs = inputs.nixpkgs.legacyPackages."${pkgs.stdenv.hostPlatform.system}";
    };

  overlays = [
    overlay-unstable
  ];
in
  import inputs.nixpkgs {
    inherit overlays system;
    config = {
      allowUnfree = true;
      packageOverrides = pkgs: {
        nur = override-nur pkgs;
      };
    };
  }
