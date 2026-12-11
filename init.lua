vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- The Neovim wrapper provides the info plugin and sets vim.g.nix_info_plugin_name.
-- Fall back to a no-op when the config is loaded outside of Nix.
do
  local ok, info = pcall(require, vim.g.nix_info_plugin_name or "nix-info")
  if not ok then
    info = setmetatable({}, {
      __call = function(_, default) return default end,
    })
  end
  info.isNix = ok
  _G.nixInfo = info
end

require('myLuaConf')
