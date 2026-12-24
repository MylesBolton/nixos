{
  description = "MylesBolton's Nix/NixOS Config";
  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://cache.lantian.pub/lantian"
      "https://nix-cache.tokidoki.dev/tokidoki"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "tokidoki:MD4VWt3kK8Fmz3jkiGoNRJIW31/QAm7l1Dcgz2Xa4hk="
    ];
  };
  inputs = {
    nixpkgs.url = "github:Nixos/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-facter-modules.url = "github:nix-community/nixos-facter-modules";
    stylix.url = "github:danth/stylix";
    nur.url = "github:nix-community/NUR";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    snowfall-lib = {
      url = "github:snowfallorg/lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-anywhere = {
      url = "github:numtide/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.disko.follows = "disko";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    nix-gaming-edge.url = "github:powerofthe69/nix-gaming-edge";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:

    let
      lib = inputs.snowfall-lib.mkLib {
        inherit inputs;
        src = ./.;

        snowfall = {
          metadata = "custom";
          namespace = "custom";
          meta = {
            name = "custom";
            title = "MylesBolton's custom Nix stuff";
          };
        };
      };

    in
    lib.mkFlake {
      inherit inputs;
      src = ./.;

      supportedSystems = [
        "x86_64-linux"
      ];

      channels-config = {
        allowUnfree = true;
        permittedInsecurePackages = [
          "radicle-node-1.10.3"
        ];
      };

      overlays = with inputs; [
        nur.overlays.default
        nix-vscode-extensions.overlays.default
        nix-gaming-edge.overlays.default
        nix-gaming-edge.overlays.proton-cachyos
        nix-cachyos-kernel.overlays.pinned
        inputs.antigravity-nix.overlays.default
      ];

      systems.modules.nixos = with inputs; [
        stylix.nixosModules.stylix
        home-manager.nixosModules.home-manager
        disko.nixosModules.disko
        comin.nixosModules.comin
        agenix.nixosModules.default
        inputs.nixos-facter-modules.nixosModules.facter
        {
          custom.services.comin.enable = true;
        }
      ];

      outputs-builder = channels: {
        formatter = channels.nixpkgs.nixfmt;
      };

    };
}
