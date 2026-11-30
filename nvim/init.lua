-- Hook into Treesitter query predicates for compatibility with Neovim 0.11/0.12
local ok_query, query = pcall(require, "vim.treesitter.query")
if ok_query then
	local old_add_predicate = query.add_predicate
	query.add_predicate = function(name, handler, options)
		local function wrapped_handler(match, pattern, bufnr, pred, metadata)
			local wrapped_match = setmetatable({}, {
				__index = function(_, key)
					local val = match[key]
					if type(val) == "table" and not pcall(function() return val:type() end) then
						return val[1]
					end
					return val
				end,
				__newindex = function(_, key, val)
					match[key] = val
				end,
				__pairs = function()
					return pairs(match)
				end
			})
			return handler(wrapped_match, pattern, bufnr, pred, metadata)
		end
		return old_add_predicate(name, wrapped_handler, options)
	end

	local old_add_directive = query.add_directive
	query.add_directive = function(name, handler, options)
		local function wrapped_handler(match, pattern, bufnr, pred, metadata)
			local wrapped_match = setmetatable({}, {
				__index = function(_, key)
					local val = match[key]
					if type(val) == "table" and not pcall(function() return val:type() end) then
						return val[1]
					end
					return val
				end,
				__newindex = function(_, key, val)
					match[key] = val
				end,
				__pairs = function()
					return pairs(match)
				end
			})
			return handler(wrapped_match, pattern, bufnr, pred, metadata)
		end
		return old_add_directive(name, wrapped_handler, options)
	end
end

-- NOTE: [[ VIM GLOBALS ]]
--
-- Set <space> as the leader key
-- See `:help mapleader`
-- Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = false

-- NOTE: [[ VIM OPTIONS ]]
-- see `:help vim.o`
-- for more options, see `:help option-list`

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

vim.o.breakindent = true -- enable break indent
vim.o.mouse = "a" -- enable mouse for all modes
vim.o.number = true -- enable line numbers - displays current line if relativenumber is also enabled
vim.o.ignorecase = true -- enable case insensitive searching
vim.o.relativenumber = true -- enable relative line numbers
vim.o.undofile = true -- save undo history
vim.o.updatetime = 250 -- decrease update time
vim.o.showmode = false -- don't show mode since it is already in the status line
vim.o.signcolumn = "yes" -- Keep signcolumn on by default
vim.o.smartcase = true -- UNLESS \C or one or more catital letters is in the search term
vim.o.splitright = true -- vertical splits to open to the right
vim.o.splitbelow = true -- horizontal splits open to the bottom
vim.o.termguicolors = true -- enable 24 bit color in the TUI
vim.o.timeout = true -- enable mapped key timeout
vim.o.timeoutlen = 500 -- 500ms timeout for multi-key mappings
vim.o.wrap = false -- disable word wrap by default

-- Set shell to powershell on Windows to avoid cmd.exe
local os = require("utils.os")
if os.is_windows then
	local powershell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
	vim.o.shell = powershell
	vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;"
	vim.o.shellredir = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode"
	vim.o.shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode"
	vim.o.shellquote = ""
	vim.o.shellxquote = ""
end

-- Change terminal cursor to a blinking line (vertical bar) in terminal insert mode
vim.opt.guicursor:append("t:ver25-blinkon500-blinkoff500-TermCursor")

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.o.list = true

--  Notice listchars is set using `vim.opt` instead of `vim.o`.
--  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
--   See `:help lua-options`
--   and `:help lua-options-guide`
vim.opt.listchars = { tab = "⇥ ", trail = "·", nbsp = "␣" }

vim.o.inccommand = "split" -- preview substitutions live while typing
vim.o.cursorline = true -- highlight the line the cursor is on
vim.o.scrolloff = 8 -- number of lines to keep visible above and below the cursor
vim.o.confirm = true -- show confirm dialog when closing an unsaved buffer

-- auto indent options
local indentWidth = 2
vim.o.expandtab = true
vim.o.shiftwidth = indentWidth
vim.o.tabstop = indentWidth
vim.o.softtabstop = indentWidth
vim.o.autoindent = true
vim.o.smarttab = true

-- NOTE: [[ KEYMAPS ]]
--  See `:help vim.keymap.set()`
require("keymaps")

-- NOTE: [[ AUTOCOMMANDS ]]
--  See `:help lua-guide-autocommands`
require("autocommands")

-- NOTE: [[ PLUGIN MANAGER: install lazy.nvim ]]
--  See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		error("Error cloning lazy.nvim:\n" .. out)
	end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- NOTE: [[ PLUGINS: install lazy plugins ]]
-- check the current status of lazy plugins by running :Lazy
-- use `?` for help and `:q` to close the lazy window
require("lazy").setup({

	-- NOTE: Plugins can also be added by using a table,
	-- with the first argument being the link and the following
	-- keys can be used to configure plugin behavior/loading/etc.
	-- For this setup, all plugins have been separated into their own files

	-- NOTE: plugins can be added with a direct link
	-- or for a github repo 'owner/repo' link
	"NMAC427/guess-indent.nvim", -- Detect tabstop and shiftwidth automatically

	-- NOTE: an entire plugin directory can be imported
	-- { import = 'plugins' },

	-- NOTE: or plugins can be imported individually
	{ import = "plugins.autopairs" }, -- inserts [({})] in matching pairs
	{ import = "plugins.blink" }, -- auto-completion
	{ import = "plugins.colorschemes" }, -- additional themes/colorschemes
	{ import = "plugins.conform" }, -- auto-formatting
	-- { import = 'plugins.debug' }, -- dap plugin for debugging code, configured for golang by default
	{ import = "plugins.gitsigns" }, -- add git status lines beside line numbers
	{ import = "plugins.indent-blankline" }, -- displays visual line indents
	{ import = "plugins.lazydev" }, -- configures LUA LSP for nvim congigs
	-- { import = 'plugins.lint' }, -- provides multiple linters
	{ import = "plugins.lsp" }, -- main LSP configuration
	{ import = "plugins.lualine" }, -- status bar
	{ import = "plugins.markdown" }, -- mdx syntax highlighting
	{ import = "plugins.mini" }, -- collection of small plugins
	{ import = "plugins.neo-tree" }, -- directory browser
	{ import = "plugins.noice" }, -- a noice looking cli
	{ import = "plugins.telescope" }, -- telescope fuzzy finder
	{ import = "plugins.treesitter" }, -- highlight, edit, and navigate code
	{ import = "plugins.todo-comments" }, -- todo/note/warn
	{ import = "plugins.which-key" }, -- displays live previews when typing keybinds
}, {
	ui = {
		-- If you are using a Nerd Font: set icons to an empty table which will use the
		-- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
		icons = vim.g.have_nerd_font and {} or {
			cmd = "⌘",
			config = "🛠",
			event = "📅",
			ft = "📂",
			init = "⚙",
			keys = "🗝",
			plugin = "🔌",
			runtime = "💻",
			require = "🌙",
			source = "📄",
			start = "🚀",
			task = "📌",
			lazy = "💤 ",
		},
	},
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
