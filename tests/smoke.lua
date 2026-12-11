-- Run from this directory: nvim --headless -i NONE '+luafile tests/smoke.lua'
assert(package.loaded.lukas, "The user configuration must be loaded")

local function equal(expected, actual, message)
  assert(vim.deep_equal(expected, actual), message .. ": " .. vim.inspect(actual))
end

equal("", vim.v.errmsg, "Startup must not report errors")
equal(vim.fn.stdpath("state") .. "/undo", vim.o.undodir, "Undo uses state directory")
equal("rwx------", vim.fn.getfperm(vim.o.undodir), "Undo directory is private")
equal(true, vim.o.swapfile, "Ordinary files retain crash recovery")
equal(require("cmp").PreselectMode.None, require("cmp").get_config().preselect, "No completion preselection")
equal("menu,menuone,noselect", require("cmp").get_config().completion.completeopt, "Completion selection is explicit")

local settings = require("mason-lspconfig.settings").current
for _, server in ipairs(settings.ensure_installed) do
  equal(true, vim.lsp.is_enabled(server), server .. " is enabled")
  assert(vim.lsp.config[server].cmd, server .. " has a native config")
end

local prefix = "/tmp/opencode/nvim-smoke-" .. vim.fn.getpid() .. "-"
local function buffer(name)
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_name(buf, prefix .. name)
  return buf
end

for _, name in ipairs({ ".env", ".env.local", "auth.json", "credentials.json", "id_rsa", "id_ed25519", "test.pem", "test.key" }) do
  -- Secret matching uses the basename, so give each fixture a real basename.
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_name(buf, prefix .. "secrets/" .. name)
  vim.api.nvim_exec_autocmds("BufNewFile", { group = "PrivateFiles", buffer = buf })
  equal(false, vim.bo[buf].undofile, name .. " disables persistent undo")
  equal(false, vim.bo[buf].swapfile, name .. " disables swap")
  equal(false, vim.bo[buf].modeline, name .. " disables modelines")
  vim.api.nvim_buf_delete(buf, { force = true })
end

local first, second = buffer("first.txt"), buffer("second.txt")
vim.api.nvim_buf_set_lines(first, 0, -1, false, { "one", "two", "three" })
vim.api.nvim_buf_set_mark(first, '"', 3, 0, {})
for _ = 1, 2 do
  vim.api.nvim_exec_autocmds("BufReadPre", { group = "RestoreCursor", buffer = first })
end
local pending = vim.api.nvim_get_autocmds({ group = "RestoreCursor", event = "FileType" })
equal(1, #pending, "Rereading does not duplicate cursor callbacks")
equal(first, pending[1].buffer, "Cursor callback belongs to the read buffer")
vim.api.nvim_exec_autocmds("FileType", { group = "RestoreCursor", buffer = second })
equal(1, #vim.api.nvim_get_autocmds({ group = "RestoreCursor", event = "FileType" }), "Unrelated FileType does not consume restoration")
vim.api.nvim_buf_call(first, function()
  vim.api.nvim_exec_autocmds("FileType", { group = "RestoreCursor", buffer = first })
  equal(3, vim.api.nvim_win_get_cursor(0)[1], "Cursor returns to its mark")
end)

local original_client = vim.lsp.get_client_by_id
local original_clients = vim.lsp.get_clients
local original_format = vim.lsp.buf.format
vim.lsp.get_client_by_id = function() return { name = "eslint" } end
for _ = 1, 2 do
  vim.api.nvim_exec_autocmds("LspAttach", { group = "LspActions", buffer = first, data = { client_id = 99999 } })
end
equal(1, #vim.api.nvim_get_autocmds({ group = "EslintFixOnSave", buffer = first }), "ESLint reattachment does not duplicate save fixes")

local format_mapping
for _, map in ipairs(vim.api.nvim_buf_get_keymap(first, "n")) do
  if map.lhs == "<F3>" then format_mapping = map end
end
assert(format_mapping and format_mapping.desc, "Formatting mapping has a description")
vim.lsp.get_clients = function()
  return { { id = 1, name = "eslint" }, { id = 2, name = "ts_ls" } }
end
local formatted
vim.lsp.buf.format = function(opts) formatted = opts end
vim.api.nvim_buf_call(first, function()
  vim.cmd("noautocmd setlocal filetype=typescript")
  format_mapping.callback()
end)
equal(2, formatted.id, "TypeScript formatting selects only ts_ls")
vim.lsp.get_clients = function() return {} end
vim.api.nvim_exec_autocmds("BufWritePre", { group = "EslintFixOnSave", buffer = first })
vim.lsp.get_client_by_id = original_client
vim.lsp.get_clients = original_clients
vim.lsp.buf.format = original_format

vim.api.nvim_buf_delete(first, { force = true })
vim.api.nvim_buf_delete(second, { force = true })
print("Configuration smoke tests passed")
vim.cmd("qa!")
