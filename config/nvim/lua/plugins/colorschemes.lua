return {

  -- Color Theme imports
  --
  -- Personal Vague Theme
  -- {
  --   "vague-theme/vague.nvim",
  --   config = function()
  --     vim.cmd("colorscheme vague")
  --   end,
  -- },
  --
  -- Omarchy Specific Nord Theme
  {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "nordfox",
    },
  },
}
