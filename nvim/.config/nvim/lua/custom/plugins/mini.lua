return {

	{ -- Collection of various small independent plugins/modules
		'echasnovski/mini.nvim',
		config = function()
			require('mini.ai').setup { n_lines = 500 }
			require('mini.surround').setup {
				mappings = {
					add = 'ys',
					delete = 'ds',
					find = '',
					find_left = '',
					highlight = '',
					replace = 'cs',
					suffix_last = '',
					suffix_next = '',
				},
				search_method = 'cover_or_next',
			}
			-- Visual-mode add is S instead of ys
			vim.keymap.del('x', 'ys')
			vim.keymap.set('x', 'S', [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true })
			-- Surround the whole line
			vim.keymap.set('n', 'yss', 'ys_', { remap = true })
			local statusline = require 'mini.statusline'
			-- set use_icons to true if you have a Nerd Font
			statusline.setup {
				use_icons = vim.g.have_nerd_font,
			}

			---@diagnostic disable-next-line: duplicate-set-field
			statusline.section_location = function()
				return '%2l:%-2v'
			end
		end,
	},

}
