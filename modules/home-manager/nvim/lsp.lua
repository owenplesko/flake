local capabilities = require("blink.cmp").get_lsp_capabilities()

-- setup conform code formatting
require("conform").setup({
	format_on_save = {
		timeout_ms = 2000,
		lsp_fallback = true,
	},

	formatters_by_ft = {
		javascript = { "prettierd" },
		javascriptreact = { "prettierd" },
		typescript = { "prettierd" },
		typescriptreact = { "prettierd" },
		json = { "prettierd" },
		yaml = { "prettierd" },
		yml = { "prettierd" },
		html = { "prettierd" },
		css = { "prettierd" },
		markdown = { "prettierd" },
		nix = { "alejandra" },
		lua = { "stylua" },
		go = { "gofumpt" },
		rust = { "rustfmt" },
		terraform = { "terraform_fmt" },
	},
})

-- setup lsp servers
vim.lsp.enable("nil_ls")
vim.lsp.enable("lua_ls")
vim.lsp.enable("gopls")
vim.lsp.enable("ts_ls")
vim.lsp.enable("tailwindcss")
vim.lsp.enable("pyright")
vim.lsp.enable("zls")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("terraformls")

-- JSON Schema completion and validation for JSON and YAML files.
vim.lsp.config("jsonls", {
	capabilities = capabilities,
	settings = {
		json = {
			validate = { enable = true },
		},
	},
})
vim.lsp.config("yamlls", {
	capabilities = capabilities,
	settings = {
		yaml = {
			completion = true,
			hover = true,
			validate = true,
		},
	},
})
vim.lsp.enable("jsonls")
vim.lsp.enable("yamlls")

-- Groovy LSP for Gradle Groovy DSL, Groovy scripts, and Jenkinsfiles.
vim.filetype.add({
	filename = {
		Jenkinsfile = "groovy",
	},
})
vim.lsp.config("groovyls", {
	cmd = { "groovy-language-server" },
	filetypes = { "groovy" },
	root_markers = {
		"Jenkinsfile",
		"build.gradle",
		"settings.gradle",
		"build.gradle.kts",
		"settings.gradle.kts",
		".git",
	},
})
vim.lsp.enable("groovyls")

-- Java LSP via nvim-jdtls
vim.api.nvim_create_autocmd("FileType", {
	pattern = "java",
	callback = function()
		local root_dir = vim.fs.root(0, {
			"gradlew",
			"build.gradle",
			"build.gradle.kts",
			"settings.gradle",
			"settings.gradle.kts",
			"pom.xml",
			".git",
		})
		if not root_dir then
			return
		end

		require("jdtls").start_or_attach({
			cmd = { "jdtls-lombok" },
			root_dir = root_dir,
			settings = {
				java = {
					configuration = {
						updateBuildConfiguration = "automatic",
					},
					import = {
						gradle = {
							enabled = true,
						},
					},
				},
			},
		})
	end,
})
