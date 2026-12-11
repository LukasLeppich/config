return {
  "nvim-telescope/telescope.nvim",
  -- The 0.1.x branch still targets the old nvim-treesitter API and crashes
  -- with "attempt to call field 'ft_to_lang' (a nil value)" on Neovim 0.12+.
  branch = "master",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    { "<C-p>", "<cmd>Telescope find_files<cr>", desc = "Fuzzy find files" },
    { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
  },
  config = function()
    require("telescope").setup({
      defaults = {
        path_display = { "truncate" },
      },
    })
  end,
}
