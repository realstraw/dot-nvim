if vim.treesitter.language.add("java") then
  vim.treesitter.start()
  -- The Java highlighter stays attached if this buffer changes filetype.
  vim.b.undo_ftplugin = vim.b.undo_ftplugin .. " | call v:lua.vim.treesitter.stop()"

  -- Tree-sitter disables the Vim syntax rules that supply syntax folds.
  if vim.wo.foldmethod == "syntax" then
    local previous_foldexpr = vim.wo.foldexpr
    local java_foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.opt_local.foldexpr = java_foldexpr
    vim.opt_local.foldmethod = "expr"

    -- Splits inherit the fold options, but filetype cleanup runs once per buffer.
    vim.b.undo_java_folds = function()
      for _, win in ipairs(vim.fn.win_findbuf(vim.api.nvim_get_current_buf())) do
        local options = vim.wo[win][0]
        if options.foldexpr == java_foldexpr then
          if options.foldmethod == "expr" then
            options.foldmethod = "syntax"
          end
          options.foldexpr = previous_foldexpr
        end
      end
    end
    vim.b.undo_ftplugin = vim.b.undo_ftplugin .. " | call b:undo_java_folds() | unlet b:undo_java_folds"
  end
end
