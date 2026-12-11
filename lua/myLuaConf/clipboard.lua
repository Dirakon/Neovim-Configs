vim.keymap.set({ "n", "v", "x" }, '<leader>y', '"+y', { noremap = true, silent = true, desc = '[Y]ank to clipboard' })
vim.keymap.set({ "n", "v", "x" }, '<C-a>', 'gg0vG$', { noremap = true, silent = true, desc = 'Select all' })
vim.keymap.set({ 'n', 'v', 'x' }, '<leader>p', '"+p', { noremap = true, silent = true, desc = '[P]aste from clipboard' })
vim.keymap.set('i', '<C-p>', '<C-r><C-p>+',
	{ noremap = true, silent = true, desc = '[P]aste from clipboard from within insert mode' })
vim.keymap.set("x", "<leader>P", '"_dP',
	{ noremap = true, silent = true, desc = '[P]aste over selection without erasing unnamed register' })

-- Returns a GitLab blob URL for the current buffer/line.
-- Uses the head of origin/master rather than the local checkout commit.
local function git_cmd(args, cwd)
  local out = vim.fn.systemlist("git -C " .. vim.fn.shellescape(cwd) .. " " .. args)
  if vim.v.shell_error ~= 0 then return nil end
  return out[1]
end

-- Handles: git@host:path  |  https://host/path  |  ssh://git@host:port/path
local function parse_remote(remote)
  local host, path = remote:match("^[%w.+-]+@([%w.%-]+):(.+)$")
  if not host then
    local rest = remote:match("^[%w]+://(.+)$")
    if rest then
      rest = rest:gsub("^[^@]*@", "") -- strip any user@ prefix
      host, path = rest:match("^([^/:]+)[^/]*/(.+)$")
    end
  end
  if not host then return nil end
  return host, (path:gsub("%.git$", ""))
end

local function gitlab_blob_link()
  local buf = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" then return nil end
  local line = vim.api.nvim_win_get_cursor(0)[1]

  local dir = vim.fn.fnamemodify(file, ":h")
  local root = git_cmd("rev-parse --show-toplevel", dir)
  local remote = root and git_cmd("remote get-url origin", root)
  -- Prefer master, fall back to main for repos that default to main.
  local sha = root and (git_cmd("rev-parse origin/master", root) or git_cmd("rev-parse origin/main", root))
  if not remote or not sha then return nil end

  local host, path = parse_remote(remote)
  if not host then return nil end

  local rel = file:sub(#root + 2) -- strip "<root>/"
  -- GitHub uses /blob/<sha>/<file>; GitLab uses /-/blob/<sha>/<file>.
  local fmt = host:find("github", 1, true)
      and "https://%s/%s/blob/%s/%s#L%d"
      or "https://%s/%s/-/blob/%s/%s#L%d"
  return string.format(fmt, host, path, sha, rel, line)
end

-- Copy GitLab blob link of current buffer/line to clipboard
vim.keymap.set('n', '<leader><S-V>', function()
    local url = gitlab_blob_link()
    if not url then
      vim.notify("Not in a git repo / no origin", vim.log.levels.WARN)
      return
    end
    vim.fn.setreg("+", url)
    vim.notify('Copied "' .. url .. '" to the clipboard!')
end, { desc = 'Copy GitLab blob link' })
