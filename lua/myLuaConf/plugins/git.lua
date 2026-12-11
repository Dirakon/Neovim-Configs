require('gitsigns').setup()

vim.keymap.set('n', '<leader>g', ':LazyGit<CR>', { desc = '[G]it UI' })
