require("config.options")
require("config.keymaps")
require("config.autocmd")
require("core.lazy")
require("core.lsp")

local function apply_theme()
  if vim.o.background == "dark" then
    vim.o.cursorline = true
    vim.opt.guicursor = vim.api.nvim_get_option_info2("guicursor", {}).default
    vim.cmd("colorscheme catppuccin-mocha")
  else
    vim.o.cursorline = false
    -- NOTE this are needed for light mode default theme
    vim.opt.guicursor = {
      "n-v-c:block-Cursor/lCursor-blinkon500-blinkoff500",
      "i-ci:ver25-CursorInsert-blinkon500-blinkoff500",
      "r-cr:hor20-CursorReplace-blinkon500-blinkoff500",
    }
    vim.cmd("colorscheme catppuccin-latte")
  end
end

vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "background",
  callback = apply_theme,
})

-- NOTE run after nvim's own VimEnter check, otherwise the colorscheme setting
-- 'background' makes nvim disable terminal background auto-detection
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = apply_theme,
})
