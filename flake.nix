{
  description = "Nix-wrapper-modules based Neovim configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixWrapperModules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fss = {
      url = "git+file:fss";
      flake = false;
    };

    # Other versions have python problems
    postingLock.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixWrapperModules,
      postingLock,
      ...
    }@inputs:
    let
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.platforms.all;

      extraPkgConfig = {
        allowUnfree = true;
        permittedInsecurePackages = [
          "dotnet-core-combined"
          "dotnet-sdk-6.0.428"
          "dotnet-sdk-wrapped-6.0.428"
          "dotnet-sdk-7.0.410"
        ];
      };

      neovimModule = nixpkgs.lib.modules.importApply ./nix/neovim.nix {
        inherit (inputs) fss;
      };
      neovimWrapper = nixWrapperModules.lib.evalModule neovimModule;
    in
    {
      wrapperModules.neovim = neovimModule;
      wrappers.neovim = neovimWrapper.config;

      overlays = {
        dev = final: _: {
          dev = self.wrappers.neovim.wrap { pkgs = final; };
        };
        default = self.overlays.dev;
      };

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config = extraPkgConfig;
          };
          custom = import ./nix/custom-packages.nix { inherit pkgs; };

          dev = self.wrappers.neovim.wrap { inherit pkgs; };
          idev = pkgs.writeShellScriptBin "idev" ''
            exec -a shell ${pkgs.neovide}/bin/neovide \
              --no-fork \
              --neovim-bin "${dev}/bin/dev" "$@"
          '';

          posting = postingLock.legacyPackages.${system}.posting;
          cliUtils = {
            lazygit = custom.lazygit;
            inherit posting;
            delta = pkgs.delta;
          };
        in
        {
          inherit dev idev;
          inherit (cliUtils) lazygit posting delta;
          default = dev;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config = extraPkgConfig;
          };
          p = self.packages.${system};
        in
        {
          default = pkgs.mkShell {
            name = "dev";
            packages = [
              p.dev
              p.idev
              p.lazygit
              p.posting
              p.delta
            ];
          };
        }
      );

      nixosModules.default = nixWrapperModules.lib.getInstallModule {
        name = "neovim";
        value = neovimModule;
      };
      homeModules.default = self.nixosModules.default;
      homeModule = self.homeModules.default;
    };
}
