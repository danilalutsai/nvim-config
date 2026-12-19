vim.pack.add { 'https://github.com/sindrets/diffview.nvim' }

-- Same shades as Claude Code's diff view (palette slots 22/28/52/88 in
-- ~/.config/ghostty/config): a dark tint for the line, a stronger one for the
-- changed text.
local add_line, add_word = "#1B2E22", "#245238"
local delete_line, delete_word = "#38202a", "#6b2f42"

local function set_diffview_colors()
  -- Side-by-side diffs (vimdiff, :Gvdiffsplit, diffview). Background only, so
  -- the code keeps its syntax colors.
  vim.api.nvim_set_hl(0, "DiffAdd", { bg = add_line })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = delete_line })
  vim.api.nvim_set_hl(0, "DiffChange", { bg = add_line })
  vim.api.nvim_set_hl(0, "DiffText", { bg = add_word })

  -- The old side of a two-way diff: the same changes in red. Windows opt in
  -- through winhighlight below. Diffview uses its own group for deleted lines.
  vim.api.nvim_set_hl(0, "DiffOldLine", { bg = delete_line })
  vim.api.nvim_set_hl(0, "DiffOldText", { bg = delete_word })
  vim.api.nvim_set_hl(0, "DiffviewDiffAddAsDelete", { bg = delete_line })

  -- Whole-line diffs have no syntax colors, so these set the text color too.
  local add = { fg = "#cdd6f4", bg = add_line }
  local delete = { fg = "#b5bbd2", bg = delete_line }

  -- Fugitive expanded file diffs use git/diff syntax groups for +/- lines.
  vim.api.nvim_set_hl(0, "diffAdded", add)
  vim.api.nvim_set_hl(0, "diffRemoved", delete)
  vim.api.nvim_set_hl(0, "Added", add)
  vim.api.nvim_set_hl(0, "Removed", delete)

  -- Neogit hunks
  vim.api.nvim_set_hl(0, "NeogitDiffAdd", add)
  vim.api.nvim_set_hl(0, "NeogitDiffAddHighlight", add)
  vim.api.nvim_set_hl(0, "NeogitDiffDelete", delete)
  vim.api.nvim_set_hl(0, "NeogitDiffDeleteHighlight", delete)

  -- Gitsigns column markers: colored sign only, no line tint.
  vim.api.nvim_set_hl(0, "GitSignsAdd", { fg = "#84c462" })
  vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#d75f5f" })
end

set_diffview_colors()

-- Re-apply after changing colorscheme
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("DiffviewCatppuccinColors", { clear = true }),
  callback = set_diffview_colors,
})

local old_side_highlights = {
  DiffAdd = "DiffOldLine",
  DiffChange = "DiffOldLine",
  DiffText = "DiffOldText",
  DiffTextAdd = "DiffOldText",
}

local function mark_old_side(winid)
  vim.api.nvim_win_call(winid, function()
    vim.opt_local.winhighlight:append(old_side_highlights)
  end)
end

require("diffview").setup {
  hooks = {
    -- "a" is the old version in two-way layouts; merge layouts are left alone.
    diff_buf_win_enter = function(_, winid, ctx)
      if ctx.symbol == "a" and ctx.layout_name:match("^diff2") then
        mark_old_side(winid)
      end
    end,
  },
}

-- Fugitive's :Gvdiffsplit: the fugitive:// window holds the old version. Skip
-- three-way conflict splits, where neither side is simply old.
vim.api.nvim_create_autocmd("OptionSet", {
  group = "DiffviewCatppuccinColors",
  pattern = "diff",
  callback = function()
    vim.schedule(function()
      local diff_wins = vim.tbl_filter(function(winid)
        return vim.wo[winid].diff
      end, vim.api.nvim_tabpage_list_wins(0))
      if #diff_wins ~= 2 then
        return
      end
      local old = vim.tbl_filter(function(winid)
        return vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(winid)):match("^fugitive://") ~= nil
      end, diff_wins)
      if #old == 1 then
        mark_old_side(old[1])
      end
    end)
  end,
})


vim.keymap.set('n', '<leader>gd', '<cmd>DiffviewOpen<CR>', {
  desc = 'Open Git diff view',
})

vim.keymap.set('n', '<leader>gD', '<cmd>DiffviewClose<CR>', {
  desc = 'Close Git diff view',
})

vim.keymap.set("n", "<C-w>X", function()
  local diffview_tab = vim.fn.tabpagenr()

  vim.cmd("DiffviewClose")

  vim.schedule(function()
    local tab_count = vim.fn.tabpagenr("$")

    if tab_count > 1 and diffview_tab <= tab_count then
      vim.cmd("tabclose " .. diffview_tab)
    end
  end)
end, {
  desc = "Close Diffview tab completely",
})
