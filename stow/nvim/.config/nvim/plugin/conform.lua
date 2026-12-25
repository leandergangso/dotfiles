vim.pack.add({
	{ src = "https://github.com/stevearc/conform.nvim" },
}, {
	load = function(plugin)
		vim.api.nvim_create_autocmd("BufReadPre", {
			once = true,
			callback = function()
				vim.cmd.packadd(plugin.spec.name)

				local conform = require("conform")

				-- The Go template parser ships as a Prettier plugin. It lives next to
				-- Prettier in the Nix profile, so pass it explicitly to the built-in
				-- prettier formatter instead of maintaining a separate wrapper.
				local prettier = vim.fn.exepath("prettier")
				local prettier_plugin = vim.fs.joinpath(
					vim.fn.fnamemodify(prettier, ":h:h"),
					"lib/node_modules/prettier-plugin-go-template/lib/index.js"
				)

				local go_template_pattern = "{{%-?%s*[%a_%.%$%(/]"

				local function has_go_template(bufnr)
					local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 200, false)
					return table.concat(lines, "\n"):find(go_template_pattern) ~= nil
				end

				conform.setup({
					formatters = {
						prettier_gotmpl = {
							command = "prettier",
							args = {
								"--plugin",
								prettier_plugin,
								"--parser",
								"go-template",
								"--stdin-filepath",
								"$FILENAME",
							},
							stdin = true,
						},
					},
					formatters_by_ft = {
						lua = { "stylua" },
						go = { "gofmt" },
						nix = { "nixfmt" },
						odin = { "odinfmt" },
						zig = { "zigfmt" },
						python = { "black", "isort" },
						astro = { "prettier" },
						svelte = { "prettier" },
						javascript = { "prettier" },
						typescript = { "prettier" },
						json = { "prettier" },
						jsonc = { "prettier" },
						yaml = { "prettier" },
						html = function(bufnr)
							if has_go_template(bufnr) then
								return { "prettier_gotmpl" }
							end
							return { "prettier" }
						end,
						gotmpl = { "prettier_gotmpl" },
						markdown = { "prettier" },
						css = { "prettier" },
						scss = { "prettier" },
						sql = { "sql_formatter" },
					},
				})

				-- format on save
				--vim.api.nvim_create_autocmd("BufWritePre", {
				--    pattern = "*",
				--    callback = function(args)
				--        conform.format({ bufnr = args.buf, lsp_format = "fallback", timeout_ms = 500 })
				--    end,
				--})

				-- format current buffer
				vim.keymap.set("n", "<leader>f", function()
					conform.format({ async = true, lsp_format = "fallback", timeout_ms = 500 })
				end, { desc = "[F]ormat buffer" })

				-- format all buffers
				--vim.keymap.set("n", "<leader>fa", function()
				--	local buffers = vim.api.nvim_list_bufs()

				--	for _, bufnr in ipairs(buffers) do
				--		-- Only format loaded, editable files (ignores things like NvimTree or terminal buffers)
				--		if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].modifiable then
				--			conform.format({ async = true, bufnr = bufnr, lsp_format = "fallback", timeout_ms = 500 })
				--		end
				--	end
				--	print("Formatted all active buffers!")
				--end, { desc = "[F]ormat [A]ll open buffers" })
			end,
		})
	end,
})
