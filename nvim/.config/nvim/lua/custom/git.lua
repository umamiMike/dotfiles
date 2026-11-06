local M = {}

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.o.diff then vim.cmd("windo set wrap") end
  end,
})

vim.opt.fillchars = {
  diff = ' ',
}

vim.opt.diffopt = {
  'internal',
  'filler',
  'closeoff',
  'context:12',
  'algorithm:histogram',
  'linematch:200',
  'indent-heuristic',
}

M.gitsigns = { -- Adds git related signs to the gutter, as well as utilities for managing changes
  'lewis6991/gitsigns.nvim',
  opts = {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
  },
}

M.gitsigns_keymaps = require 'kickstart.plugins.gitsigns' -- adds gitsigns recommend keymaps

M.whichkey_spec = {
  { '<leader>g', group = 'Git', mode = { 'n' } },
  { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
}

----- git keymaps
vim.keymap.set('n', '<leader>go', ':tab Git<CR>', { desc = 'open git in tab' })
vim.keymap.set('n', '<leader>gl', ':0Gclog<CR>', { desc = 'file history to quickfix' })
vim.keymap.set('n', '<leader>gd', ':Gvdiffsplit<CR>', { desc = 'diff the current file' })
vim.keymap.set('n', '<leader>gD', function()
  vim.ui.input({ prompt = 'Diff against revision: ' }, function(rev)
    if rev and rev ~= '' then
      vim.cmd('Gvdiffsplit ' .. rev)
    end
  end)
end, { desc = 'diff file against revision' })
vim.keymap.set('n', '<leader>gc', ':Git commit', { desc = 'Make a git commit' })
vim.keymap.set('n', '<leader>gca', ':Git commit --amend', { desc = 'Amend the commit message' })
vim.keymap.set('n', '<leader>ga', ':Git add %<CR>', { desc = 'add current file' })

----- repo keymaps
local GITEA_HOST = 'https://dev.rocketchat.app'

-- Runs git in the current buffer's directory and returns trimmed output, or nil on failure.
local function git_out(dir, ...)
  local out = vim.fn.system { 'git', '-C', dir, ... }
  if vim.v.shell_error ~= 0 then
    return nil
  end
  return vim.trim(out)
end

-- Returns 'org/repo' parsed from the origin remote, or nil.
-- Handles git@host:org/repo.git, ssh://git@host:port/org/repo.git and https://host/org/repo.git
local function remote_slug(dir)
  local remote = git_out(dir, 'remote', 'get-url', 'origin')
  if not remote or remote == '' then
    return nil
  end
  remote = remote:gsub('%.git$', ''):gsub('/$', '')
  local org, repo = remote:match '([^/:]+)/([^/:]+)$'
  if not org then
    return nil
  end
  return org .. '/' .. repo
end

-- Returns the Gitea URL for the current file and line, pinned to HEAD, or nil.
local function line_url()
  local fullpath = vim.fn.expand '%:p'
  local dir = vim.fn.expand '%:p:h'
  local slug = remote_slug(dir)
  if not slug then
    vim.notify('No origin remote found', vim.log.levels.WARN)
    return nil
  end
  local root = git_out(dir, 'rev-parse', '--show-toplevel')
  local commit = git_out(dir, 'rev-parse', 'HEAD')
  if not root or not commit then
    vim.notify('Not in a git repo', vim.log.levels.WARN)
    return nil
  end
  if root:match '^%a:' then
    root = vim.fn.systemlist({ 'wslpath', '-u', root })[1]
  end
  local prefix = root .. '/'
  local filepath = fullpath:sub(1, #prefix) == prefix and fullpath:sub(#prefix + 1) or fullpath
  local line = vim.fn.line '.'
  return ('%s/%s/src/commit/%s/%s#L%d'):format(GITEA_HOST, slug, commit, filepath, line)
end

vim.keymap.set('n', '<leader>gr', function()
  local url = line_url()
  if url then
    -- explorer.exe hands the URL to the Windows default browser; it exits 1 even on success
    local out = vim.fn.system { 'explorer.exe', url }
    if vim.v.shell_error > 1 then
      vim.notify('Could not open browser: ' .. out, vim.log.levels.WARN)
    end
  end
end, { desc = 'open line on [R]emote' })
vim.keymap.set('n', '<leader>gy', function()
  local url = line_url()
  if url then
    vim.fn.setreg('+', url)
    vim.notify('Copied: ' .. url)
  end
end, { desc = '[Y]ank remote line URL' })

return M
