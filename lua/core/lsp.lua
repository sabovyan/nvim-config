vim.lsp.enable({
  "lua_ls",
  "vtsls",
  "eslint",
  "jsonls",
  "cspell_ls",
  "tailwindcss",
  "copilot",
  "bashls",
  "astro",
  "rust_analyzer",
})

vim.diagnostic.config({
    -- virtual_lines = true,
    -- virtual_text = true,
    jump = {
      float = true,
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
        border = "rounded",
        source = true,
    },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN] = "󰀪 ",
            [vim.diagnostic.severity.INFO] = "󰋽 ",
            [vim.diagnostic.severity.HINT] = "󰌶 ",
        },
        numhl = {
            [vim.diagnostic.severity.ERROR] = "ErrorMsg",
            [vim.diagnostic.severity.WARN] = "WarningMsg",
        },
    },
})
