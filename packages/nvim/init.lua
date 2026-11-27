vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Clipboard
vim.opt.clipboard = "unnamedplus" -- use system clipboard for yank

-- Line Numbers
vim.opt.nu = true -- set line numbers
vim.opt.relativenumber = true

-- Indentation
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true -- TODO: explore tree-sitter indent

-- LSP
vim.lsp.enable({
	"nil_ls",
	"lua_ls",
	"gopls",
	"ts_ls",
	"tailwindcss",
	"pyright",
	"zls",
	"rust_analyzer",
	"clangd",
	"html",
	"cssls",
	"jsonls",
	"jdtls",
	"kotlin_language_server",
	"bashls",
	"dockerls",
	"terraformls",
	"yamlls",
	"marksman",
	"sqls",
})

-- Telescope
local telescope = require("telescope")
telescope.load_extension("fzf")

-- Keybinds
vim.keymap.set("n", "<leader>h", ":nohlsearch<CR>") -- clear highlights

-- Disable arrow keys
vim.keymap.set("", "<Up>", "<Nop>")
vim.keymap.set("", "<Down>", "<Nop>")
vim.keymap.set("", "<Left>", "<Nop>")
vim.keymap.set("", "<Right>", "<Nop>")

vim.keymap.set("n", "<leader>wa", vim.cmd.wall) -- write all

-- Code actions
vim.keymap.set("n", "<leader>ca", function()
	vim.lsp.buf.code_action()
end, { desc = "View Code Actions" })
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "LSP Definition" })

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>fr", builtin.lsp_references, { desc = "LSP References (Telescope)" })
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
