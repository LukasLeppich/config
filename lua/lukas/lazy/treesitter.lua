return {
  "nvim-treesitter/nvim-treesitter",
  -- The `main` branch is the rewritten plugin for Neovim 0.12+. The legacy
  -- `master` branch is incompatible with 0.12 and crashes with
  -- "attempt to call method 'range' (a nil value)".
  branch = "main",
  lazy = false,
  build = ":TSUpdate",

  config = function()
    require("nvim-treesitter").install({
      "lua", "vim", "vimdoc", "query", "markdown",
      "go", "gomod", "gosum", "templ",
      "html", "css", "javascript", "typescript", "tsx", "svelte", "json", "bash",
    })

    -- Highlighting is built into Neovim; enable it for any buffer whose
    -- filetype has an installed parser. Indentation is experimental, so opt
    -- in per filetype and skip the languages with known issues.
    vim.api.nvim_create_autocmd("FileType", {
      desc = "Enable treesitter highlighting and indentation",
      callback = function(args)
        if not pcall(vim.treesitter.start, args.buf) then
          return
        end
        local ft = vim.bo[args.buf].filetype
        if ft ~= "python" and ft ~= "c" then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
