require('lualine').setup({
  options = {
    icons_enabled = true,
    theme = 'auto',
    component_separators = '|',
    section_separators = '',
    globalstatus = true,
  },
  tabline = {
    lualine_a = {},
    lualine_b = { 'branch' },
    lualine_c = { { 'filename', path = 1, status = true }, 'diagnostics' },
  },
})

-- Actually fully disable the unneeded bottom statusline
vim.opt.laststatus = 0
vim.o.stl = "%{repeat('-',winwidth('.'))}"
