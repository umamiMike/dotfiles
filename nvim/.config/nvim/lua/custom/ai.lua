local M = {}

M.whichkey_spec = {
  { '<leader>a', group = '[A]I', mode = { 'n' } },
}

-- Open Claude in a tmux pane at the git root, with the current file attached.
vim.keymap.set('n', '<leader>ac', function()
  local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
  local file = vim.fn.expand('%:p')
  vim.fn.system({
    'tmux', 'split-window', '-h', '-c', root,
    'claude ' .. vim.fn.shellescape('@' .. file),
  })
end, { desc = '[C]laude in tmux pane' })

return M
