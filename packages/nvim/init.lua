-- @diagnostic global vim

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true

-- use system clipboard for yank
vim.opt.clipboard = "unnamedplus"

-- save undo history across sessions
vim.opt.undofile = true

-- sets how neovim will display certain whitespace characters in the editor.
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- enable live preview of substitutions
vim.opt.inccommand = "split"

vim.opt.ignorecase = true
vim.opt.smartcase = true

-- keep indentation on wrapped lines
vim.opt.breakindent = true

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.textwidth = 80

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.INFO] = " ",
      [vim.diagnostic.severity.HINT] = " ",
    },
  },
  virtual_text = true, -- show inline diagnostics
})

-- always show signcolumn to prevent text shifting
vim.opt.signcolumn = "yes"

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

-- enable vim global in nvim config file
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
      },
    },
  },
})

-- Keybinds
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>") -- clear highlights

vim.keymap.set("n", "<leader>ca", function()
  vim.lsp.buf.code_action()
end, { desc = "View Code Actions" })

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "LSP Definition" })

-- silently disable arrow keys in normal mode
vim.keymap.set("n", "<Left>", "<Nop>")
vim.keymap.set("n", "<Right>", "<Nop>")
vim.keymap.set("n", "<Up>", "<Nop>")
vim.keymap.set("n", "<Down>", "<Nop>")

-- Plugins
-- start treesitter highlighting on buffers that have a parser available
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(args.buf, lang)
    end
  end,
})

require("blink.cmp").setup({
  completion = {
    documentation = {
      auto_show = true,
    },
  },

  -- default blink keymaps
  keymap = {
    ["<Up>"] = { "select_prev", "fallback_to_mappings" },
    ["<Down>"] = { "select_next", "fallback_to_mappings" },

    ["<Right>"] = { "select_and_accept", "fallback" },
    ["<Left>"] = { "cancel", "fallback" },
    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },

    ["<Tab>"] = { "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "fallback" },

    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
  },
})

local telescope = require("telescope")
telescope.load_extension("fzf")

local pickers = require("telescope.builtin")

vim.keymap.set("n", "<leader>sp", pickers.builtin, { desc = "[S]earch Builtin [P]ickers" })
vim.keymap.set("n", "<leader>sb", pickers.buffers, { desc = "[S]earch [B]uffers" })
vim.keymap.set("n", "<leader>sf", pickers.find_files, { desc = "[S]earch [F]iles" })
vim.keymap.set("n", "<leader>sw", pickers.grep_string, { desc = "[S]earch Current [W]ord" })
vim.keymap.set("n", "<leader>sg", pickers.live_grep, { desc = "[S]earch by [G]rep" })
vim.keymap.set("n", "<leader>sr", pickers.resume, { desc = "[S]earch [R]esume" })

vim.keymap.set("n", "<leader>sh", pickers.help_tags, { desc = "[S]earch [H]elp" })
vim.keymap.set("n", "<leader>sm", pickers.man_pages, { desc = "[S]earch [M]anuals" })

vim.keymap.set('n', 'grr', pickers.lsp_references, { desc = 'Goto References' })

require("themery").setup({
  themes = { "catppuccin", "tokyonight", "kanagawa", "rose-pine" },
  livePreview = true,
})
vim.keymap.set("n", "<leader>t", "<cmd>Themery<CR>", { desc = "Open Themery" })

require("neo-tree").setup({
  filesystem = {
    follow_current_file = {
      enabled = true,
    },
  },
})

vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<CR>", { desc = "Toggle Neo-tree file explorer" })

local conform = require("conform")
conform.setup({
  default_format_opts = {
    lsp_format = "fallback",
  },
})
vim.keymap.set("n", "<leader>f", conform.format(), { desc = "Format Buffer" })
