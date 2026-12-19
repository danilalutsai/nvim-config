vim.pack.add {
  "https://github.com/stevearc/oil.nvim",
}

local oil = require "oil"

-- Keep filenames neutral; icons use nvim-web-devicons colors.
local colors = {
  foreground = "#c6c6c6",
  surface = "#1c1c1c",
  selection = "#3a3a3a",
  muted = "#767676",
  purple = "#cba6f7",
}

local DEFAULT_DIR_HL = "OilDefaultDir"
local DEFAULT_FILE_HL = "OilDefaultFile"

-- Cursor line background, scoped to oil windows through winhighlight below.
-- Scoped on purpose: `cursorline` is off globally (lua/options.lua), so this
-- must not become a plain CursorLine override or every code buffer picks up a
-- highlighted line.
local CURSOR_LINE_HL = "OilCursorLine"
local CONFIRM_NORMAL_HL = "OilConfirmNormal"
local CONFIRM_BORDER_HL = "OilConfirmBorder"

local function set_oil_highlights()
  vim.api.nvim_set_hl(0, DEFAULT_DIR_HL, { fg = colors.muted })
  vim.api.nvim_set_hl(0, DEFAULT_FILE_HL, { fg = colors.foreground })
  vim.api.nvim_set_hl(0, CURSOR_LINE_HL, { bg = colors.selection })
  vim.api.nvim_set_hl(0, CONFIRM_NORMAL_HL, { fg = colors.foreground, bg = colors.surface })
  vim.api.nvim_set_hl(0, CONFIRM_BORDER_HL, { fg = colors.purple, bg = colors.surface })
end

set_oil_highlights()

-- A colorscheme load wipes custom groups, so re-register on every switch.
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("OilDefaultDirHl", { clear = true }),
  callback = set_oil_highlights,
})

local FILE_LIST_WIDTH = 36

local function resize_preview_split()
  local preview_win = require("oil.util").get_preview_win()

  if not preview_win or not vim.api.nvim_win_is_valid(preview_win) then
    return
  end

  local oil_win = vim.w[preview_win].oil_source_win or vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(oil_win)
    or vim.bo[vim.api.nvim_win_get_buf(oil_win)].filetype ~= "oil"
    or vim.api.nvim_win_get_config(oil_win).relative ~= ""
    or vim.api.nvim_win_get_config(preview_win).relative ~= ""
    or vim.api.nvim_win_get_position(oil_win)[2] == vim.api.nvim_win_get_position(preview_win)[2]
  then
    return
  end

  local total_width = vim.api.nvim_win_get_width(oil_win) + vim.api.nvim_win_get_width(preview_win)
  -- Leave room for the preview when the terminal is unusually narrow.
  local list_width = math.max(1, math.min(FILE_LIST_WIDTH, total_width - 20))
  if vim.api.nvim_win_get_width(oil_win) ~= list_width then
    vim.api.nvim_win_resize(oil_win, list_width, -1, {})
  end
end

local function initialize_oil_line_numbers()
  local preview_win = require("oil.util").get_preview_win()
  for _, winid in ipairs(vim.api.nvim_list_wins()) do
    local bufnr = vim.api.nvim_win_get_buf(winid)
    if vim.bo[bufnr].filetype == "oil" or winid == preview_win then
      vim.wo[winid].number = false
      vim.wo[winid].relativenumber = false
      if winid == preview_win then
        vim.wo[winid].statuscolumn = ""
      end
    end
  end

  -- Opening a preview normally leaves focus in Oil. If an open action does
  -- focus the preview, show its numbers because it is already active.
  if preview_win and vim.api.nvim_get_current_win() == preview_win then
    vim.wo[preview_win].number = true
    vim.wo[preview_win].relativenumber = true
  end
end

local function open_oil_preview()
  oil.open_preview({ vertical = true }, function(err)
    if not err then
      initialize_oil_line_numbers()
      resize_preview_split()
    end
  end)
end

-- Oil opens with the preview already up (see the keymaps and startup hook
-- below). <leader>p closes it, or brings it back. Once open it follows the
-- cursor (update_on_cursor_moved).
local function toggle_oil_preview()
  local preview_win = require("oil.util").get_preview_win()
  if preview_win then
    vim.api.nvim_win_close(preview_win, true)
    return
  end
  open_oil_preview()
end

-- Oil's own clipboard actions go through the macOS clipboard, which only
-- carries one file and rejects visual selections. This one keeps the copied
-- oil lines instead. Each line starts with the entry's hidden id ("/12 name"),
-- so pasting it into another oil buffer stages a copy, and also removing it
-- from the source buffer stages a move. Nothing touches disk until :w.
local file_clipboard = { lines = {}, source = nil }

local function entry_id(line)
  return line:match("^/(%d+)")
end

local function clipboard_copy()
  local first, last = vim.fn.line("."), vim.fn.line(".")
  local mode = vim.api.nvim_get_mode().mode
  if mode == "v" or mode == "V" or mode == "\22" then
    first, last = vim.fn.line("v"), vim.fn.line(".")
    if first > last then first, last = last, first end
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local lines = {}
  for lnum = first, last do
    local entry = oil.get_entry_on_line(bufnr, lnum)
    local line = vim.api.nvim_buf_get_lines(bufnr, lnum - 1, lnum, true)[1]
    if entry and entry.name ~= ".." and entry_id(line) then
      table.insert(lines, line)
    end
  end
  if #lines == 0 then
    vim.notify("Oil: nothing to copy here", vim.log.levels.WARN)
    return
  end

  file_clipboard = { lines = lines, source = bufnr }
  vim.notify(("Oil: copied %d %s"):format(#lines, #lines == 1 and "entry" or "entries"))
end

local function clipboard_paste(move)
  local lines = file_clipboard.lines
  if #lines == 0 then
    vim.notify("Oil: clipboard is empty, copy with gy first", vim.log.levels.WARN)
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local source = file_clipboard.source
  if bufnr == source then
    vim.notify("Oil: already in the source folder, open the destination first", vim.log.levels.WARN)
    return
  end
  if move and not (source and vim.api.nvim_buf_is_loaded(source)) then
    vim.notify("Oil: source folder is no longer open, can't move", vim.log.levels.ERROR)
    return
  end

  local row = vim.api.nvim_win_get_cursor(0)[1]
  vim.api.nvim_buf_set_lines(bufnr, row, row, true, lines)

  if move then
    local ids = {}
    for _, line in ipairs(lines) do ids[entry_id(line)] = true end
    local source_lines = vim.api.nvim_buf_get_lines(source, 0, -1, true)
    for i = #source_lines, 1, -1 do
      if ids[entry_id(source_lines[i]) or ""] then
        vim.api.nvim_buf_set_lines(source, i - 1, i, true, {})
      end
    end
    -- The originals are gone from the source; pasting them again would copy.
    file_clipboard = { lines = {}, source = nil }
  end

  vim.notify(("Oil: %s %d %s staged, :w to apply"):format(
    move and "move of" or "copy of", #lines, #lines == 1 and "entry" or "entries"))
end

-- Fugitive's commit message window runs `set bufhidden=wipe`, which also changes
-- the global value. Oil resets files opened from the preview to that global
-- value, so after a commit every such file would close (or ask to save) when
-- Oil opens. Put the default back first: register this before oil.setup,
-- because Oil does its reset on the same events.
vim.go.bufhidden = ""
vim.api.nvim_create_autocmd({ "BufWinEnter", "WinNew", "WinEnter" }, {
  group = vim.api.nvim_create_augroup("OilGlobalBufhidden", { clear = true }),
  callback = function()
    if vim.go.bufhidden ~= "" then
      vim.go.bufhidden = ""
    end
  end,
})

oil.setup({
  default_file_explorer = true,

  -- Review the full list of pending filesystem changes on every save.
  skip_confirm_for_simple_edits = false,

  confirmation = {
    border = "rounded",
    win_options = {
      winblend = 0,
      winhighlight = "Normal:" .. CONFIRM_NORMAL_HL
        .. ",NormalFloat:" .. CONFIRM_NORMAL_HL
        .. ",FloatBorder:" .. CONFIRM_BORDER_HL,
    },
  },

  -- Hidden oil buffers would otherwise be wiped after 2s, taking any pending
  -- dd with them. Keeps a cut alive while navigating to the target directory.
  cleanup_delay_ms = false,

  -- Those kept buffers would otherwise show a stale listing when reopened.
  -- Reload a folder when files change on disk; buffers with unsaved edits are
  -- left alone.
  watch_for_changes = true,

  columns = {
    "icon",
  },

  view_options = {
    show_hidden = true,
    -- macOS protects ~/.Trash; keep Oil's automatic preview out of it.
    is_always_hidden = function(name, bufnr)
      if name ~= ".Trash" or vim.fn.has("macunix") ~= 1 then
        return false
      end
      local dir = oil.get_current_dir(bufnr)
      local home_dir = vim.fn.expand("~"):gsub("/+$", "")
      return dir ~= nil and dir:gsub("/+$", "") == home_dir
    end,
    -- Give names neutral colors independently of the icon colors.
    highlight_filename = function(entry, is_hidden, _is_link_target, is_link_orphan)
      -- Dotfiles stay dimmed, orphan links keep their error color.
      if is_hidden or is_link_orphan then
        return nil
      end
      return entry.type == "directory" and DEFAULT_DIR_HL or DEFAULT_FILE_HL
    end,
  },

  win_options = {
    number = false,
    relativenumber = false,
    signcolumn = "no",
    list = false,
    cursorline = true,
    winhighlight = "CursorLine:" .. CURSOR_LINE_HL,
  },

  preview_win = {
    update_on_cursor_moved = true,
    preview_method = "load",
    win_options = {
      -- Start without numbers; the preview gets them when it receives focus.
      number = false,
      relativenumber = false,
      signcolumn = "no",
      statuscolumn = "",
    },
  },

  keymaps = {
    ["<CR>"] = "actions.select",

    -- Stage a deletion; Oil applies it only after :w and confirmation.
    ["D"] = { '"_dd', mode = "n", desc = "Stage file deletion" },

    ["<Tab>"] = "actions.select",
    ["<S-Tab>"] = "actions.parent",

    ["<C-v>"] = "actions.select_vsplit",
    ["<C-b>"] = "actions.select_split",
    ["<C-s>"] = "actions.select_split",
    ["v"] = false,
    ["V"] = false,

    ["<leader>p"] = { callback = toggle_oil_preview, desc = "Toggle preview" },
    -- Oil's default preview key; drop it so the global <C-p> (previous search
    -- result) works in Oil too.
    ["<C-p>"] = false,

    -- y/p/x stay unmapped so plain Vim editing drives file moves: dd a line,
    -- navigate, p it, then :w. Oil keeps the entry's hidden id through the
    -- register, so that round trip is a move and not a delete plus create.
    -- gy/gp/gP: oil's own file clipboard (see clipboard_copy above). Works on
    -- a visual selection: gy, go to the destination, gp copies, gP moves.
    ["gy"] = { callback = clipboard_copy, mode = { "n", "x" }, desc = "Copy entries" },
    ["gp"] = { callback = function() clipboard_paste(false) end, desc = "Paste copied entries" },
    ["gP"] = { callback = function() clipboard_paste(true) end, desc = "Move copied entries here" },
    -- macOS clipboard, for Finder and other apps (one file at a time).
    -- Paste is on v (as in Cmd+V) because <leader>p toggles the preview.
    ["<leader>y"] = "actions.copy_to_system_clipboard",
    ["<leader>v"] = "actions.paste_from_system_clipboard",
    ["<leader>V"] = { "actions.paste_from_system_clipboard", opts = { delete_original = true } },
    -- Oil maps these by default; let the global vim/HerdR navigation handle them.
    ["<C-h>"] = false,
    ["<C-l>"] = false,
    ["q"] = "actions.close",
  },
})

-- From the preview window, go back to the listing next to it instead of opening
-- a second one over the file. The file stays a temporary preview: only <CR> or
-- <Tab> opens it for real. Returns false when there is no such listing.
local function focus_listing_from_preview()
  local winid = vim.api.nvim_get_current_win()
  if not vim.w[winid].oil_preview then
    return false
  end

  local oil_win = vim.w[winid].oil_source_win
  if oil_win
    and vim.api.nvim_win_is_valid(oil_win)
    and vim.bo[vim.api.nvim_win_get_buf(oil_win)].filetype == "oil"
  then
    vim.api.nvim_set_current_win(oil_win)
    return true
  end

  -- The listing is gone, so this is a regular window with an open file now.
  -- Oil loads previews with bufhidden=wipe; undo that or the file would close.
  local bufnr = vim.api.nvim_win_get_buf(winid)
  if vim.b[bufnr].oil_preview_buffer then
    vim.b[bufnr].oil_preview_buffer = nil
    vim.bo[bufnr].bufhidden = ""
    vim.bo[bufnr].buflisted = true
  end
  vim.wo[winid].previewwindow = false
  vim.w[winid].oil_preview = nil
  vim.w[winid].oil_source_win = nil
  vim.w[winid].oil_entry_id = nil
  return false
end

-- Open Oil with the preview split already up. oil.open takes the preview opts
-- itself and runs the callback once the buffer has loaded, so there's no need
-- to poll for the cursor entry.
local function open_oil_with_preview()
  if focus_listing_from_preview() then
    return
  end
  oil.open(nil, { preview = { vertical = true } }, function(err)
    if not err then
      initialize_oil_line_numbers()
      resize_preview_split()
    end
  end)
end

vim.keymap.set("n", "<leader>c", open_oil_with_preview, {
  desc = "Open Oil with preview",
})

vim.keymap.set("n", "-", open_oil_with_preview, {
  desc = "Open parent directory with preview",
})

-- Keep the file list width stable when navigating or resizing the terminal.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("OilAutoPreview", { clear = true }),
  pattern = "OilEnter",
  callback = function()
    vim.schedule(function()
      initialize_oil_line_numbers()
      resize_preview_split()
    end)
  end,
})

local function restore_regular_window_line_numbers(winid)
  local bufnr = vim.api.nvim_win_get_buf(winid)
  if vim.bo[bufnr].filetype == "oil" or vim.bo[bufnr].buftype ~= "" then
    return
  end

  local preview_win = require("oil.util").get_preview_win()
  if winid == preview_win and vim.api.nvim_get_current_win() ~= preview_win then
    vim.wo[winid].number = false
    vim.wo[winid].relativenumber = false
    return
  end

  -- Oil can leave window-local numbering and statuscolumn overrides behind
  -- when a regular buffer replaces its listing or preview. Reapply the normal
  -- hybrid setup to regular file windows.
  vim.wo[winid].number = true
  vim.wo[winid].relativenumber = true
  vim.wo[winid].statuscolumn = vim.go.statuscolumn
end

-- Also repair already-open windows when this config is sourced again.
for _, winid in ipairs(vim.api.nvim_list_wins()) do
  restore_regular_window_line_numbers(winid)
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "WinEnter" }, {
  group = "OilAutoPreview",
  callback = function()
    local winid = vim.api.nvim_get_current_win()
    restore_regular_window_line_numbers(winid)
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(winid) then
        restore_regular_window_line_numbers(winid)
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("WinEnter", {
  group = "OilAutoPreview",
  callback = function()
    local winid = vim.api.nvim_get_current_win()
    local preview_win = require("oil.util").get_preview_win()
    if preview_win and vim.api.nvim_win_is_valid(preview_win) then
      local focused = winid == preview_win
      vim.wo[preview_win].number = focused
      vim.wo[preview_win].relativenumber = focused
    end
    if winid ~= preview_win and vim.bo[vim.api.nvim_win_get_buf(winid)].filetype == "oil" then
      vim.wo[winid].number = false
      vim.wo[winid].relativenumber = false
    end
  end,
})

vim.api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
  group = "OilAutoPreview",
  callback = function()
    vim.schedule(resize_preview_split)
  end,
})

-- `nvim .` (or any single directory argument) lands in Oil through
-- default_file_explorer. Open the preview for that first listing too.
-- oil.setup above has already rewritten a directory argument to an oil:// URL
-- by the time this runs.
local startup_arg = vim.fn.argc() == 1 and vim.fn.argv(0) or ""
if startup_arg:match("^oil://") or vim.fn.isdirectory(startup_arg) == 1 then
  vim.api.nvim_create_autocmd("VimEnter", {
    group = "OilAutoPreview",
    once = true,
    callback = function()
      local bufnr = vim.api.nvim_get_current_buf()
      if vim.bo[bufnr].filetype ~= "oil" then
        return
      end
      -- Waits for the listing to render, or runs now if it already has.
      require("oil.util").run_after_load(bufnr, open_oil_preview)
    end,
  })
end

-- Safety net for watch_for_changes. Oil's watcher drops events that arrive
-- while a listing has unsaved edits or a save is running, and macOS can
-- coalesce or miss directory events, so a listing could stay stale until :w.
-- Two checks keep every visible listing current, however it was opened:
--   * entering an oil window / Neovim regaining focus: rerender right away;
--   * every second: rerender only when the folder's entries really changed.
-- Listings with unsaved edits are never touched.
local oil_view = require("oil.view")
local oil_loading = require("oil.loading")
local oil_mutator = require("oil.mutator")

local function dir_signature(dir)
  local names = {}
  local handle = vim.uv.fs_scandir(dir)
  if not handle then
    return nil
  end
  while true do
    local name, kind = vim.uv.fs_scandir_next(handle)
    if not name then
      break
    end
    names[#names + 1] = name .. "\0" .. (kind or "")
  end
  table.sort(names)
  return table.concat(names, "\n")
end

local function refresh_oil_buffer(bufnr, force)
  if not vim.api.nvim_buf_is_valid(bufnr)
    or vim.bo[bufnr].filetype ~= "oil"
    or vim.bo[bufnr].modified
    or oil_loading.is_loading(bufnr)
    or oil_mutator.is_mutating()
  then
    return
  end
  local dir = oil.get_current_dir(bufnr)
  if not dir then
    return
  end
  local signature = dir_signature(dir)
  if not force and signature == vim.b[bufnr].oil_auto_signature then
    return
  end
  local first_check = vim.b[bufnr].oil_auto_signature == nil
  vim.b[bufnr].oil_auto_signature = signature
  -- The first look at a listing only records it, unless asked to refresh.
  if first_check and not force then
    return
  end
  oil_view.render_buffer_async(bufnr)
end

local function visible_oil_buffers()
  local seen, list = {}, {}
  for _, winid in ipairs(vim.api.nvim_list_wins()) do
    local bufnr = vim.api.nvim_win_get_buf(winid)
    if not seen[bufnr] and vim.bo[bufnr].filetype == "oil" then
      seen[bufnr] = true
      list[#list + 1] = bufnr
    end
  end
  return list
end

local oil_refresh_group = vim.api.nvim_create_augroup("OilAutoRefresh", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter", "FocusGained", "TermLeave", "ShellCmdPost" }, {
  group = oil_refresh_group,
  callback = function()
    vim.schedule(function()
      for _, bufnr in ipairs(visible_oil_buffers()) do
        refresh_oil_buffer(bufnr, true)
      end
    end)
  end,
})

if _G.oil_auto_refresh_timer then
  _G.oil_auto_refresh_timer:stop()
  _G.oil_auto_refresh_timer:close()
end
_G.oil_auto_refresh_timer = vim.uv.new_timer()
_G.oil_auto_refresh_timer:start(1000, 1000, vim.schedule_wrap(function()
  for _, bufnr in ipairs(visible_oil_buffers()) do
    refresh_oil_buffer(bufnr, false)
  end
end))
