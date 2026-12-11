{ pkgs }:
let
  custom = import ./custom-packages.nix { inherit pkgs; };
in
{
  packages = with pkgs; [
    # General tooling
    universal-ctags
    ripgrep
    fd
    custom.lazygit
    typescript

    # Language servers
    nix-doc
    nixd
    lua-language-server
    omnisharp-roslyn
    clang-tools
    pyright
    jdt-language-server
    metals
    coursier
    fsautocomplete
    ocaml
    ocamlPackages.ocaml-lsp
    ocamlPackages.ocamlformat
    dune_3
    sourcekit-lsp
    rust-analyzer
    marksman
    typos-lsp
    netcoredbg
    lemminx
    typescript-language-server
    bash-language-server
    vscode-langservers-extracted
    postgres-language-server
    gopls

    # Formatters
    black
    csharpier
    nixfmt

    # Required by easy-dotnet-nvim
    dotnetCorePackages.sdk_10_0
  ];
}
