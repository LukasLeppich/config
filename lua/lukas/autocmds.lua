-- Restore the cursor to its last position when reopening a file.
-- See :help last-position-jump
local restore_cursor = vim.api.nvim_create_augroup("RestoreCursor", { clear = true })

vim.api.nvim_create_autocmd("BufReadPre", {
  group = restore_cursor,
  callback = function(event)
    vim.api.nvim_clear_autocmds({
      group = restore_cursor,
      event = "FileType",
      buffer = event.buf,
    })
    vim.api.nvim_create_autocmd("FileType", {
      group = restore_cursor,
      buffer = event.buf,
      once = true,
      callback = function()
        local line = vim.fn.line("'\"")
        local last = vim.fn.line("$")
        local ft = vim.bo.filetype

        if
          line >= 1
          and line <= last
          and not ft:find("commit")
          and not vim.tbl_contains({ "xxd", "gitrebase" }, ft)
          and not vim.opt.diff:get()
        then
          vim.cmd([[normal! g`"]])
        end
      end,
    })
  end,
})

-- Avoid persisting contents of common secret files. This is a heuristic, not
-- a substitute for keeping credentials out of ordinary text files.
local private_files = vim.api.nvim_create_augroup("PrivateFiles", { clear = true })
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "BufFilePost" }, {
  group = private_files,
  desc = "Disable recovery/history files for common secret paths",
  callback = function(event)
    local name = vim.fs.basename(event.file)
    if
      name == ".env"
      or name:match("^%.env%.")
      or name == "auth.json"
      or name == "credentials.json"
      or name == "id_rsa"
      or name == "id_ed25519"
      or name:match("%.pem$")
      or name:match("%.key$")
    then
      vim.bo[event.buf].undofile = false
      vim.bo[event.buf].swapfile = false
      vim.bo[event.buf].modeline = false
    end
  end,
})
