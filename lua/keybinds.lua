do
  -- Visual mode:
  -- Select lines, then Space + Tab creates a manual fold.
  -- zf only works when 'foldmethod' is "manual" or "marker" — the Tree-sitter
  -- "expr" method from options.lua rejects it with E350. Switch this window to
  -- manual first. Tree-sitter folds in this window are dropped in exchange.
  vim.keymap.set("x", "<leader><Tab>", function()
    if vim.wo.foldmethod ~= "manual" then
      vim.wo.foldmethod = "manual"
    end
    vim.cmd("normal! zf")
  end, {
    noremap = true,
    silent = true,
    desc = "Fold selected lines",
  })

  -- Folding current automatic code block
  vim.keymap.set("n", "<leader><Tab>", "za", {
    noremap = true,
    silent = true,
    desc = "Toggle current code fold",
  })

  -- Space alone opens the closed fold under the cursor. In diffs it also closes
  -- it again. Space is the leader too, so this runs after 'timeoutlen'.
  vim.keymap.set("n", "<Space>", function()
    local on_closed_fold = vim.fn.foldclosed(".") ~= -1
    local in_diff_fold = vim.wo.diff and vim.fn.foldlevel(".") > 0
    return (on_closed_fold or in_diff_fold) and "za" or "<Space>"
  end, {
    expr = true,
    desc = "Open fold under cursor",
  })

  vim.keymap.set("n", "<leader>z", "zM", {
    noremap = true,
    silent = true,
    desc = "Close all folds",
  })

  vim.keymap.set("n", "<leader>Z", "zR", {
    noremap = true,
    silent = true,
    desc = "Open all folds",
  })

  vim.keymap.set("n", "]j", "<C-i>", {
    noremap = true,
    silent = true,
    desc = "Jump forward",
  })

  vim.keymap.set("n", "[j", "<C-o>", {
    noremap = true,
    silent = true,
    desc = "Jump backward",
  })

  vim.keymap.set("n", "<leader>k", "<cmd>help!<CR>", {
    desc = "Help for word under cursor" ,
  })

  -- Ghostty sends <C-i> apart from <Tab>, but Nvim falls back to the <Tab>
  -- indent map when <C-i> has no map of its own. Pin it to the jumplist.
  vim.keymap.set("n", "<C-i>", "<C-i>", {
    noremap = true,
    silent = true,
    desc = "Jump forward",
  })

  -- In the final window, close its buffer and return to another open buffer.
  -- Show the welcome screen only when no other listed buffer remains.
  vim.keymap.set("n", "<C-w>c", function()
    if vim.fn.tabpagenr('$') == 1 and vim.fn.winnr('$') == 1 then
      local current = vim.api.nvim_get_current_buf()
      local has_other_buffer = false
      for _, buffer in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if buffer.bufnr ~= current then
          has_other_buffer = true
          break
        end
      end

      vim.cmd.bdelete()
      if not has_other_buffer then
        vim.cmd.intro()
      end
    else
      vim.cmd.quit()
    end
  end, {
    noremap = true,
    silent = true,
    desc = "Close current window",
  })

  -- clear search highlights when pressing <esc>
  vim.keymap.set('n', '<esc>', '<cmd>nohlsearch<cr>')

  -- indent/outdent: whole line from the indentation, otherwise only the text
  -- right of the cursor (or selection start)
  local function indent_unit()
    return vim.bo.expandtab and string.rep(' ', vim.fn.shiftwidth()) or '\t'
  end

  -- 0-based byte column of the first non-blank character
  local function indent_end(line)
    return #line:match('^%s*')
  end

  vim.keymap.set('v', '<tab>', function()
    local from, to = vim.fn.getpos('v'), vim.fn.getpos('.')
    if vim.fn.mode() ~= 'v' or from[2] ~= to[2] then
      return '>gv'
    end

    local lnum = from[2]
    local first, last = math.min(from[3], to[3]), math.max(from[3], to[3])
    if first - 1 <= indent_end(vim.fn.getline(lnum)) then
      return '>gv'
    end

    vim.schedule(function()
      local unit = indent_unit()
      vim.api.nvim_buf_set_text(0, lnum - 1, first - 1, lnum - 1, first - 1, { unit })
      vim.fn.setpos("'<", { 0, lnum, first + #unit, 0 })
      vim.fn.setpos("'>", { 0, lnum, last + #unit, 0 })
      vim.cmd.normal { 'gv', bang = true }
    end)
    return '<Esc>'
  end, { expr = true, desc = 'Indent selection' })
  vim.keymap.set('v', '<s-tab>', '<gv')

  vim.keymap.set('n', '<tab>', function()
    if not vim.bo.modifiable then
      return '<Ignore>'
    end

    local col = vim.fn.col('.') - 1
    if col <= indent_end(vim.fn.getline('.')) then
      return '>>'
    end

    return 'i' .. indent_unit() .. '<Esc>l'
  end, { expr = true, desc = 'Indent line, or text right of cursor' })

  vim.keymap.set('n', '<s-tab>', function()
    local line = vim.fn.getline('.')
    local col = vim.fn.col('.') - 1
    if col <= indent_end(line) then
      return '<<'
    end

    -- keep one blank so words left of the cursor don't get joined
    local blanks = #line:sub(1, col):match('%s*$') - 1
    local count = math.min(blanks, vim.bo.expandtab and vim.fn.shiftwidth() or 1)
    return count > 0 and count .. 'X' or '<Ignore>'
  end, { expr = true, desc = 'Outdent line, or text right of cursor' })

  -- Move current line or selected text
  vim.keymap.set('n', '<C-S-j>', '<cmd>move .+1<CR>==', { desc = 'Move line down' })
  vim.keymap.set('n', '<C-S-k>', '<cmd>move .-2<CR>==', { desc = 'Move line up' })
  vim.keymap.set('x', '<C-S-j>', ":move '>+1<CR>gv=gv", { desc = 'Move selection down' })
  vim.keymap.set('x', '<C-S-k>', ":move '<-2<CR>gv=gv", { desc = 'Move selection up' })

  -- Replace word under cursor in the whole file; live preview via inccommand
  -- y = replace, n = skip, a = all remaining, q = quit
  vim.keymap.set('n', '<leader>rn', function()
    require('plugins.search_replace').start()
  end, { desc = 'Review and replace search matches' })

  vim.keymap.set('x', '<leader>rn', function()
    local text = table.concat(vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() }), '\n')
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    require('plugins.search_replace').start(text)
  end, { desc = 'Review and replace selection' })

  vim.keymap.set('n', '<leader>rw', [[:%s/\<<C-r><C-w>\>//gc<Left><Left><Left>]], { desc = 'Replace word in file' })

  -- Line navigation
  vim.keymap.set('n', '<S-l>', '$', { desc = 'Go to end of line' })
  vim.keymap.set('n', '<S-h>', toggle_line_start, { desc = 'Toggle line start' })
  vim.keymap.set('x', '<S-l>', '$', { desc = 'Select to end of line' })
  vim.keymap.set('x', '<S-h>', toggle_line_start_motion, {
    expr = true,
    desc = 'Select to toggled line start',
  })
  vim.keymap.set('o', '<S-l>', '$', { desc = 'To end of line' })
  vim.keymap.set('o', '<S-h>', toggle_line_start_motion, {
    expr = true,
    desc = 'To toggled line start',
  })

  -- Start with zl/zh, then repeat l/h to scroll eight columns at a time.
  local function horizontal_scroll_mode(key)
    local count = vim.v.count1
    local scroll_step = 8

    while true do
      if key ~= 'l' and key ~= 'h' then
        if key ~= '\027' then
          vim.api.nvim_feedkeys(key, 'm', false)
        end
        return
      end

      vim.cmd('normal! ' .. (count * scroll_step) .. 'z' .. key)
      vim.cmd('redraw')
      count = 1

      local ok, next_key = pcall(vim.fn.getcharstr)
      if not ok then return end
      key = next_key
    end
  end

  vim.keymap.set('n', 'zl', function()
    horizontal_scroll_mode('l')
  end, { desc = 'Scroll right eight columns (repeat l)' })
  vim.keymap.set('n', 'zh', function()
    horizontal_scroll_mode('h')
  end, { desc = 'Scroll left eight columns (repeat h)' })

  -- Window commands
  vim.keymap.set('n', '<C-w>v', '<cmd>vnew<CR>', { desc = 'Open new vertical window' })
  vim.keymap.set('n', '<C-w>V', '<cmd>new<CR>', { desc = 'Open new horizontal window' })
  -- Splits only through <C-w>v / <C-w>V: switch off the built-in ones.
  -- New empty buffer in the current window (no split).
  vim.keymap.set('n', '<C-w>n', '<cmd>enew<CR>', { desc = 'Open new buffer in this window' })
  vim.keymap.set('n', '<C-w><C-n>', '<Nop>')
  vim.keymap.set('n', '<C-w>s', '<Nop>')
  vim.keymap.set('n', '<C-w><C-s>', '<Nop>')
  vim.keymap.set('n', '<C-w>S', '<Nop>')

  -- Close every window on screen together with its buffer, then show the most
  -- recent listed buffer that was not on screen, or the start screen if none.
  -- A buffer with unsaved changes is kept (hidden) instead of being deleted.
  vim.keymap.set('n', '<C-w>x', function()
    if vim.fn.tabpagenr('$') > 1 then
      vim.cmd.tabclose()
      return
    end

    local shown = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      shown[vim.api.nvim_win_get_buf(win)] = true
    end

    local target, last_used = nil, -1
    for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if not shown[info.bufnr] and info.lastused > last_used then
        target, last_used = info.bufnr, info.lastused
      end
    end

    vim.cmd('silent! only')
    if target then
      vim.api.nvim_set_current_buf(target)
    else
      vim.cmd.enew()
    end

    local kept = 0
    for buf in pairs(shown) do
      if vim.api.nvim_buf_is_valid(buf) and buf ~= vim.api.nvim_get_current_buf() then
        if vim.bo[buf].modified then
          kept = kept + 1
        else
          pcall(vim.api.nvim_buf_delete, buf, {})
        end
      end
    end

    if not target then
      vim.cmd.intro()
    end
    if kept > 0 then
      vim.notify(kept .. ' buffer(s) with unsaved changes kept open', vim.log.levels.WARN)
    end
  end, { desc = 'Close all windows and their buffers' })
  -- Start with <C-w>, then press or hold a resize key (no <C-w>) to repeat.
  -- The keys stay mapped buffer-locally until one second passes without a
  -- resize; existing buffer mappings are restored afterwards. No on_key check:
  -- kitty-protocol terminals send extra key events that would end it early.
  local resize_commands = {
    ['>'] = 'vertical resize +1',
    ['<'] = 'vertical resize -1',
    ['+'] = 'resize +1',
    ['-'] = 'resize -1',
    ['='] = 'wincmd =',
  }
  -- Kitty-keyboard terminals (Ghostty, herdr) can send shifted symbols as
  -- <S-.> instead of >, so accept both spellings of every resize key.
  local resize_keys = {
    ['>'] = '>', ['<S-.>'] = '>', ['<S->>'] = '>',
    ['<'] = '<', ['<S-,>'] = '<', ['<S-<>'] = '<',
    ['+'] = '+', ['<S-=>'] = '+', ['<S-+>'] = '+',
    ['-'] = '-',
    ['='] = '=',
  }
  local resize_timer = vim.uv.new_timer()
  local resize_state -- { buf = number, saved = { [key] = maparg dict } }

  local function stop_resize()
    resize_timer:stop()
    local state = resize_state
    resize_state = nil
    if not state or not vim.api.nvim_buf_is_valid(state.buf) then return end
    vim.api.nvim_buf_call(state.buf, function()
      for key in pairs(resize_keys) do
        pcall(vim.keymap.del, 'n', key, { buffer = state.buf })
        if state.saved[key] then vim.fn.mapset(state.saved[key]) end
      end
    end)
  end

  local function resize(key, count)
    for _ = 1, count do
      vim.cmd(resize_commands[key])
    end
    if not resize_state then
      local buf = vim.api.nvim_get_current_buf()
      resize_state = { buf = buf, saved = {} }
      for lhs, cmd_key in pairs(resize_keys) do
        local existing = vim.fn.maparg(lhs, 'n', false, true)
        if existing.buffer == 1 then resize_state.saved[lhs] = existing end
        vim.keymap.set('n', lhs, function()
          resize(cmd_key, vim.v.count1)
        end, { buffer = buf, nowait = true, desc = 'Resize window (repeat)' })
      end
    end
    resize_timer:stop()
    resize_timer:start(1000, 0, vim.schedule_wrap(stop_resize))
  end

  for lhs, cmd_key in pairs(resize_keys) do
    vim.keymap.set('n', '<C-w>' .. lhs, function()
      resize(cmd_key, vim.v.count1)
    end, { desc = 'Resize window (press/hold key to repeat)' })
  end
  -- gc toggles the comment on the current line (3gc: three lines). With a
  -- selection, Neovim's default visual gc handles it. gcc is removed so that gc
  -- fires right away instead of waiting for a second c.
  pcall(vim.keymap.del, 'n', 'gcc')
  vim.keymap.set('n', 'gc', function()
    return require('vim._comment').operator() .. '_'
  end, { expr = true, desc = 'Toggle comment line' })
  vim.keymap.set('n', 'N', '<cmd>bnext<CR>', { desc = 'Go to next buffer' })
  vim.keymap.set('n', 'P', '<cmd>bprevious<CR>', { desc = 'Go to previous buffer' })
  vim.keymap.set('n', '<C-n>', 'n', { desc = 'Next search result' })
  vim.keymap.set('n', '<C-p>', 'N', { desc = 'Previous search result' })
  vim.keymap.set('n', 'zz', 'zt', { desc = 'Place current line at top' })
  -- gw, not gq: gq goes through the LSP formatexpr, which won't wrap lines.
  vim.keymap.set('n', '<leader>w', 'gwip', { desc = 'Wrap paragraph to textwidth' })
  vim.keymap.set('x', '<leader>w', 'gw', { desc = 'Wrap selection to textwidth' })

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
  vim.keymap.set('n', '<leader>d', function()
    vim.diagnostic.open_float(nil, { scope = 'cursor' })
  end, { desc = 'Show diagnostic message' })

  -- Exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- Jump between functions
  vim.keymap.set("n", "]f", "]m", { desc = "Next function" })
  vim.keymap.set("n", "[f", "[m", { desc = "Previous function" })

  -- Merge conflicts (diff mode only; otherwise keep built-in behavior)
  local function diff_map(lhs, cmd, desc)
    vim.keymap.set("n", lhs, function()
      return vim.wo.diff and ("<cmd>" .. cmd .. "<CR>") or lhs
    end, { expr = true, silent = true, desc = desc })
  end

  diff_map("gh", "diffget //2", "Choose left conflict version")
  diff_map("gl", "diffget //3", "Choose right conflict version")

  -- Visual mode: only take the selected lines instead of the whole chunk
  local function diff_vmap(lhs, cmd, desc)
    vim.keymap.set("x", lhs, function()
      return vim.wo.diff and (":" .. cmd .. "<CR>") or lhs
    end, { expr = true, silent = true, desc = desc })
  end

  diff_vmap("gh", "diffget //2", "Choose selected lines from left")
  diff_vmap("gl", "diffget //3", "Choose selected lines from right")
  diff_map("gH", "Gread //2", "Choose entire file from ours/left")
  diff_map("gL", "Gread //3", "Choose entire file from theirs/right")

  vim.keymap.set("n", "D", vim.diagnostic.open_float, { desc = "Show diagnostic" })

-- clear search highlights and multicursors when pressing <esc>
vim.keymap.set('n', '<esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
end, { desc = 'Clear search highlight and multicursors' })

end
