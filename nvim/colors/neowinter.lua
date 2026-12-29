local MiniHues = require 'mini.hues'

local palette

if vim.o.background == 'dark' then
	palette = MiniHues.make_palette {
		background = '#0f191f',
		foreground = '#b4bdc3',
		accent = 'azure',
		saturation = 'lowmedium',
	}
else
	palette = MiniHues.make_palette {
		background = '#ebf7fc',
		foreground = '#26332f',
		accent = 'azure',
		saturation = 'high',
	}
end

MiniHues.apply_palette(palette)
vim.g.colors_name = 'neowinter'
