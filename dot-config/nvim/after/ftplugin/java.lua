if vim.treesitter.language.add("java") then
  vim.treesitter.start()
  -- The Java highlighter stays attached if this buffer changes filetype.
  vim.b.undo_ftplugin = vim.b.undo_ftplugin .. " | call v:lua.vim.treesitter.stop()"

  -- Tree-sitter disables the Vim syntax rules that supply syntax folds.
  if vim.wo.foldmethod == "syntax" then
    vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.opt_local.foldmethod = "expr"
    vim.b.undo_ftplugin = vim.b.undo_ftplugin .. " | setlocal foldmethod< foldexpr<"
  end
end
