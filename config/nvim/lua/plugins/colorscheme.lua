-- Dracula in a dark terminal, Alucard (its light variant) in a light one.
-- 'background' follows the macOS appearance through auto-dark-mode, because
-- Rex does not report its background color to Neovim.
local function apply_theme()
  vim.cmd.colorscheme(vim.o.background == "light" and "alucard" or "dracula")
end

return {
  -- LazyVim's bundled themes, unused here
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },
  { "dracula/vim", name = "dracula" },
  { "f-person/auto-dark-mode.nvim", opts = {} },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        apply_theme()
        vim.api.nvim_create_autocmd("OptionSet", {
          pattern = "background",
          nested = true,
          callback = apply_theme,
        })
      end,
    },
  },
}
