do
  vim.loader.enable()

  -- oil.nvim is the file explorer. Disable netrw and nightly's built-in
  -- directory viewer (runtime/plugin/dir.lua) so neither grabs `nvim .` or
  -- `:e dir/` before oil does.
  vim.g.loaded_netrw = 1
  vim.g.loaded_netrwPlugin = 1
  vim.g.loaded_nvim_dir_plugin = true

  vim.g.mapleader = " "
  vim.g.maplocalleader = " "

  vim.g.have_nerd_font = true

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.numberwidth = 4
  -- Wrap long lines visually at the window edge, keeping words together.
  vim.o.wrap = true
  vim.o.linebreak = true
  -- Conventional code-width guide; wrapping does not insert newlines.
  vim.o.colorcolumn = "80"
  -- Hybrid numbering: absolute on the cursor row, relative everywhere else, and
  -- nothing on the continuation rows of a wrapped line (v:virtnum > 0 there).
  --
  -- Every branch is guarded by &number / &relativenumber, the padding included.
  -- A 'statuscolumn' replaces the built-in number column outright and is drawn
  -- whether or not those options are on, so without the guards it kept painting
  -- numbers in the buffers that switch them off -- :Man and :help both do, in
  -- their runtime ftplugins, and got a hybrid column anyway.
  vim.o.statuscolumn = table.concat {
    '%{&number || &relativenumber ? " " : ""}',
    '%{v:virtnum == 0 && &number && v:relnum == 0 ? v:lnum : ""}',
    '%{v:virtnum == 0 && &relativenumber && v:relnum != 0 ? " " : ""}',
    '%=',
    '%{v:virtnum == 0 && &relativenumber && v:relnum != 0 ? v:relnum : ""}',
    '%{&number || &relativenumber ? " " : ""}',
  }

  local function clear_special_buffer_columns()
    local filetype = vim.bo.filetype:lower()
    local bufname = vim.api.nvim_buf_get_name(0):lower()

    if (vim.bo.buftype == "help" or filetype == "help") and bufname:find("fugitive", 1, true) then
      vim.opt_local.number = false
      vim.opt_local.relativenumber = false
      vim.opt_local.statuscolumn = " "
    end
  end

  vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter", "WinEnter" }, {
    group = vim.api.nvim_create_augroup("SpecialBufferColumns", { clear = true }),
    callback = function()
      vim.schedule(clear_special_buffer_columns)
    end,
  })

  vim.o.textwidth = 0
  vim.opt.formatoptions:remove({ 't', 'c' })

  vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
    group = vim.api.nvim_create_augroup("DisableAutoTextWrap", { clear = true }),
    callback = function()
      vim.opt_local.textwidth = 0
      vim.opt_local.formatoptions:remove({ 't', 'c' })
    end,
  })

  vim.o.mouse = 'a'
  vim.o.showmode = false
  vim.opt.guicursor = 'n-v-c-sm:block-blinkon0-blinkoff0-Cursor/lCursor,i-ci-ve:ver25-blinkwait200-blinkon200-blinkoff200-Cursor/lCursor,r-cr-o:block-blinkon0-blinkoff0-Cursor/lCursor,t:block-blinkon0-blinkoff0-TermCursor'

  -- Smart automatic code folding using Tree-sitter
  function _G.treesitter_foldexpr()
    local bufnr = vim.api.nvim_get_current_buf()

    if not vim.api.nvim_buf_is_valid(bufnr) then
      return "0"
    end

    local ok, result = pcall(vim.treesitter.foldexpr)
    return ok and result or "0"
  end

  vim.o.foldmethod = "expr"
  vim.o.foldexpr = "v:lua.treesitter_foldexpr()"
  vim.o.foldenable = true
  vim.o.foldlevel = 99
  vim.o.foldlevelstart = 99
  vim.o.foldcolumn = "0"
  vim.o.foldminlines = 1
  vim.o.foldtext = 'v:lua.fold_text()'
  -- Draw subtle boundaries between split windows. Fugitive relies heavily on
  -- splits for its status, index, and commit-message panes.
  vim.opt.fillchars:append({
    fold = ' ',
    vert = '│',
    horiz = '─',
    horizup = '┴',
    horizdown = '┬',
    vertleft = '┤',
    vertright = '├',
    verthoriz = '┼',
  })

  function _G.fold_text()
    local line = vim.fn.getline(vim.v.foldstart):gsub('^%s+', '')
    local folded_lines = vim.v.foldend - vim.v.foldstart + 1

    return {
      { line .. '  ', 'Folded' },
      { 'ᐅ  ', 'FoldArrow' },
      { ('%d lines folded'):format(folded_lines), 'Folded' },
    }
  end

  function _G.toggle_line_start()
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.api.nvim_get_current_line()
    local first_non_blank = line:find('%S')

    if first_non_blank == nil then
      vim.api.nvim_win_set_cursor(0, { row, 0 })
      return
    end

    local first_non_blank_col = first_non_blank - 1
    local target_col = col == first_non_blank_col and 0 or first_non_blank_col

    vim.api.nvim_win_set_cursor(0, { row, target_col })
  end

  function _G.toggle_line_start_motion()
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.fn.getline(row)
    local first_non_blank = line:find('%S')

    if first_non_blank == nil then
      return '0'
    end

    local first_non_blank_col = first_non_blank - 1

    return col == first_non_blank_col and '0' or '^'
  end

  vim.schedule(function()
    vim.o.clipboard = "unnamedplus"
  end)

  vim.o.breakindent = true
  vim.o.undofile = true
  -- No swap files: no recovery prompts ("Found a swap file..."), files are saved straight away.
  vim.opt.swapfile = false
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.signcolumn = 'no'
  vim.o.updatetime = 250
  vim.o.timeoutlen = 300
  vim.o.splitright = true
  vim.o.splitbelow = true
  vim.o.list = true
  vim.o.autoindent = true
  vim.o.smartindent = true
  vim.o.expandtab = true
  vim.o.tabstop = 2
  vim.o.softtabstop = 2
  vim.o.shiftwidth = 2

  vim.opt.listchars = {
    tab = '» ',
    leadmultispace = '» ',
    trail = '·',
    nbsp = '␣',
  }

  vim.o.inccommand = 'split'
  vim.o.cursorline = false
  -- Highlight the quickfix/location-list row with Telescope's selection color.
  vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter', 'WinEnter' }, {
    group = vim.api.nvim_create_augroup('QuickfixCursorLine', { clear = true }),
    callback = function()
      if vim.bo.filetype == 'qf' then
        if not vim.w.quickfix_cursorline_restore then
          vim.w.quickfix_cursorline_restore = {
            cursorline = vim.wo.cursorline,
            cursorlineopt = vim.wo.cursorlineopt,
            winhighlight = vim.wo.winhighlight,
          }
        end
        vim.wo.cursorline = true
        vim.wo.cursorlineopt = 'line'
        vim.opt_local.winhighlight:append({ CursorLine = 'QuickFixLine' })
      elseif vim.w.quickfix_cursorline_restore then
        local previous = vim.w.quickfix_cursorline_restore
        vim.wo.cursorline = previous.cursorline
        vim.wo.cursorlineopt = previous.cursorlineopt
        vim.wo.winhighlight = previous.winhighlight
        vim.w.quickfix_cursorline_restore = nil
      end
    end,
  })
  vim.o.scrolloff = 12

  -- Ask before saving or discarding changes when quitting or closing a buffer.
  vim.o.autowrite = false
  vim.o.autowriteall = false
  vim.o.confirm = true
end
