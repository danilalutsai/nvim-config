vim.pack.add { 'https://github.com/axvr/photon.vim' }
vim.o.termguicolors = true -- colorizer errors without it

-- Overrides on top of upstream photon. Groups whose upstream value already
-- matches are left out; diff colors live in diffview.lua.
local c = {
  background =        '#0f0f0f',
  foreground =        '#d4d4d4',
  types =             '#8f8f8f',
  deep_background =   '#1c1c1c',
  surface =           '#303030',
  selection =         '#3a3a3a',
  search =            '#9f72d4',
  search_foreground = '#e6f4ff',
  current_search =    '#e3905d',
  visual =            '#49384f',
  subtle =            '#444444',
  comment =           '#626262',
  muted =             '#767676',
  yellow =            '#ded362',
  purple =            '#c999ff',
  cursor =            '#ffab70',
  red =               '#d75f5f',
  green =             '#62c25f',
  brown =             '#a88854',
}

local highlights = {
  ['@keyword'] = { fg = c.purple },
  ['@keyword.conditional.ternary.typescript'] = { fg = c.foreground },
  ['@comment'] = { fg = c.brown },
  ['@string'] = { fg = c.green },
  ['@number'] = { fg = c.foreground },
  ['@boolean'] = { fg = c.foreground },
  ['@number.float'] = { fg = c.foreground },
  ['@type'] = { fg = c.foreground },
  ['@type.builtin'] = { fg = c.foreground },
  ['@type.css'] = { fg = c.purple },
  ['@punctuation'] = { fg = c.foreground },
  ['@punctuation.special'] = { fg = c.foreground },
  ['@string.vue'] = { fg = c.foreground },
  -- Standalone HTML matches the HTML blocks in Vue files.
  ['@tag.html'] = { fg = c.types },
  ['@tag.delimiter.html'] = { fg = c.types },
  ['@tag.attribute.html'] = { fg = c.purple },
  ['@string.html'] = { fg = c.foreground },
  ['@tag.attribute'] = { fg = c.purple },
  ['@string.regexp'] = { fg = c.types },
  ['@constant.builtin'] = { fg = c.purple },
  ['@constructor'] = { fg = c.foreground },
  ['@constructor.javascript'] = { fg = c.purple },
  ['@constructor.typescript'] = { fg = c.purple },
  ['@lsp.type.class'] = { fg = c.foreground },
  ['@character.special'] = { fg = c.foreground },
  ['@label.typescript'] = { fg = c.foreground },
  -- Markdown: headings purple, text white, syntax markers gray.
  ['@markup.heading'] = { fg = c.purple },
  ['@markup.strong'] = { fg = c.foreground },
  ['@markup.italic'] = { fg = c.foreground },
  ['@markup.strikethrough'] = { fg = c.types },
  ['@markup.raw'] = { fg = c.types },
  ['@markup.raw.markdown_inline'] = { fg = c.foreground },
  ['@markup.raw.block'] = { fg = c.foreground },
  ['@markup.link'] = { fg = c.foreground },
  ['@markup.link.url'] = { fg = c.types },
  ['@markup.list'] = { fg = c.types },
  ['@markup.list.checked'] = { fg = c.foreground },
  ['@markup.quote'] = { fg = c.types },
  ['@label.markdown'] = { fg = c.types },
  ['@punctuation.special.markdown'] = { fg = c.types },
  ['@punctuation.delimiter.markdown'] = { fg = c.types },
  ['@punctuation.delimiter.markdown_inline'] = { fg = c.types },
  ['@string.escape.markdown_inline'] = { fg = c.types },
  Normal = { fg = c.foreground, bg = c.background },
  -- Upstream resolved bg=bg against its own Normal, so these need it again.
  NonText = { fg = c.subtle, bg = c.background },
  Comment = { fg = c.comment, bg = c.background },
  Conceal = { fg = c.comment, bg = c.background },
  Constant = { fg = c.purple, bg = c.background },
  Number = { fg = c.foreground },
  Float = { fg = c.foreground },
  Identifier = { fg = c.foreground, bg = c.background },
  Statement = { fg = c.muted, bg = c.background },
  Operator = { fg = c.foreground, bg = c.background },
  PreProc = { fg = c.red, bg = c.background },
  Type = { fg = c.types, bg = c.background },
  Special = { fg = c.types },
  DiagnosticUnnecessary = { fg = '#909090' },
  Underlined = { fg = c.foreground },
  StatusLine = { fg = c.purple, bg = c.selection },
  WinSeparator = { fg = c.background, bg = c.background },
  Title = { fg = c.foreground },
  CursorLineNr = { fg = c.purple, bg = c.surface },
  Cursor = { fg = c.background, bg = c.cursor },
  lCursor = { fg = c.background, bg = c.cursor },
  TermCursor = { fg = c.background, bg = c.cursor },
  Visual = { bg = '#454545' },
  VisualNOS = { bg = '#454545' },
  Pmenu = { bg = c.deep_background },
  PmenuSel = { fg = c.purple, bg = c.surface },
  BlinkCmpDoc = { fg = c.foreground, bg = c.deep_background },
  BlinkCmpDocBorder = { fg = c.foreground, bg = c.deep_background },
  BlinkCmpDocSeparator = { fg = c.foreground, bg = c.deep_background },
  BlinkCmpSignatureHelp = { fg = c.foreground, bg = c.deep_background },
  BlinkCmpSignatureHelpBorder = { fg = c.foreground, bg = c.deep_background },
  TelescopeSelection = { bg = c.surface },
  TelescopeSelectionCaret = { fg = c.purple, bg = c.surface },
  TelescopePreviewLine = { bg = c.surface },
  IncSearch = { fg = c.background, bg = c.current_search },
  CurSearch = { fg = c.background, bg = c.current_search },
  Search = { fg = c.search_foreground, bg = c.search },
  Directory = { fg = c.purple },
  MatchParen = { fg = c.red, bg = '#522a2a' },
  SpellCap = { fg = c.green },
  QuickFixLine = { bg = c.visual },
  helpHyperTextJump = { fg = c.purple, bg = c.background },
  -- Replace Neovim's cyan/blue Info, Hint and Changed (diagnostics, gitsigns,
  -- Oil link to them).
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.purple },
  DiagnosticInfo = { fg = c.brown },
  DiagnosticHint = { fg = c.brown },
  DiagnosticOk = { fg = c.green },
  Changed = { fg = c.purple },
  OilCreate = { fg = c.green },
  OilCopy = { fg = c.green },
  OilRestore = { fg = c.green },
  -- gitsigns derives these from Changed before this theme loads.
  GitSignsStagedChange = { fg = c.brown },
  GitSignsStagedChangeCul = { fg = c.brown },
  GitSignsStagedChangeNr = { fg = c.brown },
  GitSignsStagedChangedelete = { fg = c.brown },
  GitSignsStagedChangedeleteCul = { fg = c.brown },
  GitSignsStagedChangedeleteNr = { fg = c.brown },
}

local decorations = { 'italic', 'underline', 'undercurl', 'underdouble', 'underdotted', 'underdashed' }

-- No bold anywhere except the matching pair. With `strip`, italics and
-- underlines go too.
local function set_weights(strip)
  if vim.g.colors_name ~= 'photon' then return end
  for group, spec in pairs(vim.api.nvim_get_hl(0, {})) do
    if not spec.link then
      if strip then
        for _, d in ipairs(decorations) do spec[d] = nil end
      end
      spec.default = nil
      spec.bold = group == 'MatchParen'
      vim.api.nvim_set_hl(0, group, spec)
    end
  end
end

vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('PhotonPalette', { clear = true }),
  pattern = 'photon',
  callback = function()
    for group, spec in pairs(highlights) do
      vim.api.nvim_set_hl(0, group, spec)
    end
    set_weights(true)
    vim.schedule(set_weights)
    -- :terminal uses Neovim's default colors, not upstream photon's.
    for i = 0, 15 do vim.g['terminal_color_' .. i] = nil end
  end,
})

-- Plugins loaded after the theme bring their own bold groups.
vim.api.nvim_create_autocmd('VimEnter', {
  group = 'PhotonPalette',
  callback = function() vim.defer_fn(set_weights, 0) end,
})

vim.cmd.colorscheme 'photon'
