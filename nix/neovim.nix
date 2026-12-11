{ fss }:
{
  config,
  pkgs,
  wlib,
  ...
}:
let
  custom = import ./custom-packages.nix { inherit pkgs; };
  plugins = import ./plugins.nix {
    inherit fss pkgs;
    mkPlugin = config.nvim-lib.mkPlugin;
  };
  runtime = import ./runtime.nix { inherit pkgs; };
in
{
  imports = [ wlib.wrapperModules.neovim ];

  config = {
    # Keep the old nixCats binary name. The customized lazygit config in
    # nix/custom-packages.nix invokes `dev` directly.
    binName = "dev";

    # Preserve the old `configDirName = "nixCats-nvim"` data directory.
    env.NVIM_APPNAME = "nixCats-nvim";

    settings.config_directory = ./..;

    specs = plugins.specs;
    runtimePkgs = runtime.packages;

    info = {
      useVscodeLspOverOmnisharp = true;
      useCsharpierOverRoslynFormat = true;
      net9RoslynPath = "${custom.roslynLs pkgs.dotnetCorePackages.sdk_9_0}/bin/Microsoft.CodeAnalysis.LanguageServer";
      net10RoslynPath = "${custom.roslynLs pkgs.dotnetCorePackages.sdk_10_0}/bin/Microsoft.CodeAnalysis.LanguageServer";
      tsPath = "${pkgs.typescript}/bin/tsserver";
    };
  };
}
