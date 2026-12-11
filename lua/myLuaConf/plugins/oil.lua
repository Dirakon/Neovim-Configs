local function oil()
  vim.cmd 'Oil'
end

vim.keymap.set('n', '-', oil, { desc = 'up to directory level' })

require("oil").setup({
  default_file_explorer = true,
  columns = { "icon" },
  lsp_file_methods = {
    autosave_changes = "unmodified",
  },
  keymaps = {
    ["g?"] = "actions.show_help",
    ["<CR>"] = "actions.select",
    ["<C-c>"] = "actions.close",
    ["<f5>"] = "actions.refresh",
    ["-"] = "actions.parent",
    ["gs"] = "actions.change_sort",
    ["gx"] = "actions.open_external",
    ["g."] = "actions.toggle_hidden",
    ["g\\"] = "actions.toggle_trash",
  },
  use_default_keymaps = false,
  view_options = {
    show_hidden = false,
    natural_order = true,
    case_insensitive = false,
    sort = {
      { "type", "asc" },
      { "name", "asc" },
    },
  },
})

-- Close buffers when files are deleted in Oil
vim.api.nvim_create_autocmd("User", {
  desc = "Close buffers when files are deleted in Oil",
  pattern = "OilActionsPost",
  callback = function(args)
    if args.data.err then return end
    for _, action in ipairs(args.data.actions) do
      if action.type == "delete" then
        local _, path = require("oil.util").parse_url(action.url)
        local bufnr = vim.fn.bufnr(path)
        if bufnr ~= -1 then vim.api.nvim_buf_delete(bufnr, { force = true }) end
      end
    end
  end,
})
