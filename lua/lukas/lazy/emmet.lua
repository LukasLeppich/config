return {
  "olrtg/nvim-emmet",
  -- Requires emmet-language-server, already enabled in lsp.lua.
  keys = {
    {
      "<leader>xe",
      "<cmd>lua require('nvim-emmet').wrap_with_abbreviation()<cr>",
      mode = { "n", "v" },
      desc = "Wrap with abbreviation",
    },
  },
}
