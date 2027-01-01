return {
  "lewis6991/gitsigns.nvim",
  opts = {
    -- Color the line numbers, leaving the sign column to diagnostics.
    signcolumn = false,
    numhl = true,
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")

      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end

      -- Jump between hunks, keeping the builtin ]c and [c in diff mode.
      local function nav(key, direction)
        return function()
          if vim.wo.diff then
            vim.cmd.normal({ vim.v.count1 .. key, bang = true })
          else
            gitsigns.nav_hunk(direction)
          end
        end
      end
      map("n", "]c", nav("]c", "next"), "Next hunk")
      map("n", "[c", nav("[c", "prev"), "Previous hunk")

      map("n", "<Leader>hp", gitsigns.preview_hunk, "Preview hunk")
      map("n", "<Leader>hs", gitsigns.stage_hunk, "Stage or unstage hunk")
      map("n", "<Leader>hr", gitsigns.reset_hunk, "Reset hunk")
      map("x", "<Leader>hs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Stage selected lines")
      map("x", "<Leader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Reset selected lines")
      map("n", "<Leader>hb", function()
        gitsigns.blame_line({ full = true })
      end, "Blame line")
    end,
  },
}
