return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    "hrsh7th/nvim-cmp",
    {
      "mason-org/mason-lspconfig.nvim",
      dependencies = { "mason-org/mason.nvim" },
    },
  },

  config = function()
    local servers = {
      "gopls", "html", "cssls", "emmet_language_server", "jsonls", "tailwindcss",
      "ts_ls", "eslint", "lua_ls", "vimls", "templ", "svelte",
    }

    vim.lsp.config("*", {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
    })

    vim.lsp.config("lua_ls", {
      on_init = function(client)
        local root = client.root_dir
        -- Respect project-specific Lua settings outside this configuration.
        if
          root
          and root ~= vim.fn.stdpath("config")
          and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc"))
        then
          return
        end
        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
          runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
          workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
          diagnostics = { globals = { "vim" } },
        })
      end,
      settings = { Lua = {} },
    })

    vim.lsp.config("emmet_language_server", {
      init_options = {
        showAbbreviationSuggestions = true,
        showSuggestionsAsSnippets = true,
        includeLanguages = {
          svelte = "html",
        },
      },
    })

    local actions = vim.api.nvim_create_augroup("LspActions", { clear = true })
    local eslint_save = vim.api.nvim_create_augroup("EslintFixOnSave", { clear = true })

    -- Choose one formatter, never every client attached to a web buffer.
    local formatters = {
      go = "gopls", gomod = "gopls", gowork = "gopls",
      html = "html", css = "cssls", scss = "cssls", less = "cssls",
      json = "jsonls", jsonc = "jsonls", lua = "lua_ls", templ = "templ",
      javascript = "ts_ls", javascriptreact = "ts_ls",
      typescript = "ts_ls", typescriptreact = "ts_ls",
    }
    local function format_buffer()
      local bufnr = vim.api.nvim_get_current_buf()
      local preferred = formatters[vim.bo[bufnr].filetype]
      local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/formatting" })
      local selected
      for _, client in ipairs(clients) do
        if client.name == preferred then
          selected = client
          break
        end
      end
      if not selected and #clients == 1 then
        selected = clients[1]
      end
      if not selected then
        vim.notify("No unambiguous LSP formatter for this buffer", vim.log.levels.WARN)
        return
      end
      vim.lsp.buf.format({ bufnr = bufnr, id = selected.id, async = true })
    end

    vim.api.nvim_create_autocmd("LspAttach", {
      group = actions,
      desc = "LSP actions and ESLint save fixes",
      callback = function(event)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
        end
        map("n", "gh", vim.lsp.buf.hover, "LSP hover")
        map("n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
        map("n", "go", vim.lsp.buf.type_definition, "Go to type definition")
        map("n", "gr", vim.lsp.buf.references, "Find references")
        map("n", "gs", vim.lsp.buf.signature_help, "Signature help")
        map("n", "<F2>", vim.lsp.buf.rename, "Rename symbol")
        map({ "n", "x" }, "<F3>", format_buffer, "Format with one LSP client")
        map("n", "<F4>", vim.lsp.buf.code_action, "Code action")

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.name == "eslint" then
          vim.api.nvim_clear_autocmds({ group = eslint_save, buffer = event.buf })
          vim.api.nvim_create_autocmd("BufWritePre", {
            group = eslint_save,
            buffer = event.buf,
            desc = "Apply ESLint fixes before saving",
            callback = function(args)
              -- The native lspconfig config supplies this buffer-local command.
              if #vim.lsp.get_clients({ bufnr = args.buf, name = "eslint" }) > 0 then
                vim.cmd("LspEslintFixAll")
              end
            end,
          })
        end
      end,
    })

    require("mason-lspconfig").setup({
      ensure_installed = servers,
      automatic_enable = false,
    })
    vim.lsp.enable(servers)

    local cmp = require("cmp")
    cmp.setup({
      sources = { { name = "nvim_lsp" } },
      preselect = cmp.PreselectMode.None,
      completion = { completeopt = "menu,menuone,noselect" },
      mapping = cmp.mapping.preset.insert({
        ["<CR>"] = cmp.mapping.confirm({ select = false }),
        ["<Tab>"] = cmp.mapping.confirm({ select = true }),
        ["<C-f>"] = cmp.mapping(function(fallback)
          if vim.snippet.jumpable(1) then
            vim.snippet.jump(1)
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<C-b>"] = cmp.mapping(function(fallback)
          if vim.snippet.jumpable(-1) then
            vim.snippet.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
      }),
    })
  end,
}
