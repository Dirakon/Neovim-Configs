{ mkPlugin, fss, pkgs }:
let
  v = pkgs.vimPlugins;
in
{
  specs = {
    fss = mkPlugin "fss.nvim" fss;

    lint = [ v.nvim-lint ];
    format = [ v.conform-nvim ];
    markdown = [ v.markdown-preview-nvim ];
    themes = [ v.catppuccin-nvim v.transparent-nvim ];

    completion = with v; [
      nvim-cmp
      cmp-ai
      luasnip
      friendly-snippets
      cmp_luasnip
      cmp-buffer
      cmp-path
      cmp-nvim-lua
      cmp-nvim-lsp
      cmp-cmdline
      cmp-nvim-lsp-signature-help
      cmp-cmdline-history
      lspkind-nvim
    ];

    telescope = with v; [
      telescope-nvim
      plenary-nvim
      telescope-fzf-native-nvim
      telescope-ui-select-nvim
      telescope-live-grep-args-nvim
    ];

    lsp = with v; [
      nvim-lspconfig
      none-ls-nvim
      fidget-nvim
      lualine-lsp-progress
      langmapper-nvim
      nvim-metals
      omnisharp-extended-lsp-nvim
      roslyn-nvim
      easy-dotnet-nvim
      Ionide-vim
    ];

    treesitter = with v; [
      nvim-treesitter.withAllGrammars
      nvim-treesitter-textobjects
      vim-illuminate
    ];

    git = with v; [
      gitsigns-nvim
      vim-fugitive
      vim-rhubarb
      lazygit-nvim
    ];

    debug = with v; [
      nvim-nio
      nvim-dap
      nvim-dap-ui
      nvim-dap-virtual-text
    ];

    ui = with v; [
      lualine-nvim
      which-key-nvim
      indent-blankline-nvim
      nvim-web-devicons
    ];

    editor = with v; [
      mini-nvim
      leap-nvim
      BufOnly-vim
      harpoon2
      faster-nvim
      nvim-spider
      auto-session
      comment-nvim
      vim-sleuth
      vim-repeat
      undotree
      nvim-surround
      oil-nvim
      nvim-tree-lua
    ];
  };
}
