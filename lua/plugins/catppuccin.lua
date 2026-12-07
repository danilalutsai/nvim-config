vim.pack.add { { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' } }

local palette = {
  base = '#1e1e2e',
  mantle = '#181825',
  crust = '#11111b',

  surface0 = '#313244',
  surface1 = '#45475a',
  surface2 = '#585b70',
  overlay0 = '#6c7086',
  overlay1 = '#7f849c',
  overlay2 = '#9399b2',

  subtext0 = '#cdd6f4',
  subtext1 = '#cdd6f4',
  text = '#cdd6f4',

  rosewater = '#f5e0dc',
  flamingo = '#f38ba8',
  pink = '#f5c2e7',
  mauve = '#c8a4f5',
  red = '#f38ba8',
  maroon = '#eba0ac',
  peach = '#ffb080',
  yellow = '#e0c996',
  green = '#7ede95',
  teal = '#94e2d5',
  sky = '#94e2d5',
  sapphire = '#74c7ec',
  blue = '#8cb4f5',
  lavender = '#cdd6f4',
}

require('catppuccin').setup {
  flavour = 'mocha',
  color_overrides = {
    mocha = palette,
  },
  transparent_background = true,
  no_italic = true,
  integrations = { blink_cmp = true },
  lsp_styles = {
    underlines = {
      errors = { 'undercurl' },
      warnings = { 'undercurl' },
      information = { 'undercurl' },
      hints = { 'undercurl' },
      ok = { 'undercurl' },
    },
  },

  custom_highlights = function(colors)
    local float = { bg = colors.base }
    local border = { fg = colors.surface1, bg = colors.base }
    local transparent = 'NONE'
    local tag = { fg = colors.base, bg = colors.red, style = { 'bold' } }
    local function tag_bg(bg) return { fg = colors.base, bg = bg, style = { 'bold' } } end

    return {
      Visual = { bg = colors.surface1, style = {} },
      VisualNOS = { bg = colors.surface1, style = {} },
      WinSeparator = { fg = colors.surface1 },
      VertSplit = { fg = colors.surface1 },
      LineNr = { fg = colors.surface2 }, -- dimmer than comments (overlay1)
      CursorLineNr = { fg = colors.text, style = { 'bold' } },
      Comment = { fg = colors.overlay1 },
      ['@comment'] = { fg = colors.overlay0 },
      ['@comment.todo'] = tag,
      ['@comment.error'] = tag,
      ['@comment.note'] = tag_bg(colors.green),
      ['@comment.warning'] = tag_bg(colors.yellow),
      ['@constant.comment'] = { fg = colors.mauve },
      ['@number.comment'] = { fg = colors.peach },
      Todo = tag,
      ['@tag'] = { fg = colors.mauve },
      ['@tag.builtin'] = { fg = colors.mauve },
      htmlTagName = { fg = colors.mauve },
      ['@lsp.type.class'] = { fg = colors.yellow },
      ['@lsp.type.interface'] = { fg = colors.yellow },
      ['@lsp.type.type'] = { fg = colors.yellow },
      ['@lsp.typemod.type.declaration'] = { fg = colors.yellow },
      ['@lsp.typemod.interface.declaration'] = { fg = colors.yellow },
      ['@lsp.mod.defaultLibrary'] = { fg = colors.text },
      ['@lsp.type.typeParameter'] = { fg = colors.text },
      ['@lsp.typemod.member.defaultLibrary'] = { fg = colors.blue },
      ['@type'] = { fg = colors.text },
      ['@type.builtin'] = { fg = colors.text },
      ['@property.css'] = { fg = colors.text },
      ['@property.scss'] = { fg = colors.text },
      -- this, super, self, console, document, window and other built-in globals.
      -- The milka_* captures come from after/queries/ecma/highlights.scm.
      ['@variable.builtin'] = { fg = colors.teal },
      ['@variable.milka_red'] = { fg = colors.teal },
      ['@variable.milka_console'] = { fg = colors.text },
      ['@lsp.typemod.variable.defaultLibrary'] = { fg = colors.teal },
      ['@variable.parameter'] = { fg = colors.maroon },
      ['@variable.parameter.builtin'] = { fg = colors.maroon },
      ['@lsp.type.parameter'] = { fg = colors.maroon },
      ['@lsp.typemod.enumMember'] = { fg = colors.text },

      Operator = { fg = colors.text },
      Delimiter = { fg = colors.text },
      ['@operator'] = { fg = colors.text },
      ['@punctuation'] = { fg = colors.text },
      ['@punctuation.bracket'] = { fg = colors.text },
      ['@punctuation.delimiter'] = { fg = colors.text },
      ['@punctuation.special'] = { fg = colors.text },
      ['@punctuation.milka_quote'] = { fg = colors.text },
      ['@tag.delimiter'] = { fg = colors.text },

      Underlined = { style = {} },
      markdownLinkText = { fg = colors.blue, style = {} },
      ['@string.special.url'] = { fg = colors.blue, style = {} },
      ['@markup.link.url'] = { fg = colors.blue, style = {} },
      ['@string.special.url.comment'] = { fg = colors.overlay0, style = {} }, -- links inside comments
      ['@markup.underline'] = { style = {} },
      ['MatchParen'] = { fg = "#ffd500", bg = "#635408", bold = true },
      Pmenu = { fg = colors.text, bg = colors.base },
      PmenuSel = { bg = colors.surface0, style = {} },
      PmenuMatchSel = { style = {} },
      PmenuKindSel = { bg = colors.surface0, fg = colors.blue, style = {} },
      PmenuSbar = { bg = colors.base },
      PmenuThumb = { bg = colors.surface1 },

      BlinkCmpMenu = float,
      BlinkCmpMenuBorder = border,
      BlinkCmpMenuSelection = { bg = colors.surface0, style = {} },
      BlinkCmpScrollBarGutter = { bg = colors.base },
      BlinkCmpScrollBarThumb = { bg = colors.surface1 },

      BlinkCmpDoc = float,
      BlinkCmpDocBorder = border,
      BlinkCmpDocSeparator = border,

      BlinkCmpSignatureHelp = float,
      BlinkCmpSignatureHelpBorder = border,

      TelescopeNormal = { fg = colors.text, bg = transparent },
      TelescopePromptNormal = { fg = colors.text, bg = transparent },
      TelescopeResultsNormal = { fg = colors.text, bg = transparent },
      TelescopePreviewNormal = { fg = colors.text, bg = transparent },
      TelescopeBorder = { fg = colors.surface1, bg = transparent },
      TelescopePromptBorder = { fg = colors.surface1, bg = transparent },
      TelescopeResultsBorder = { fg = colors.surface1, bg = transparent },
      TelescopePreviewBorder = { fg = colors.surface1, bg = transparent },
      TelescopeTitle = { fg = colors.surface2, bg = transparent },

      TelescopeSelection = { fg = colors.text, bg = colors.surface1, style = {} },
      TelescopeSelectionCaret = { fg = colors.green, bg = colors.surface1, style = {} },
      TelescopePreviewLine = { bg = colors.surface1 },
      TelescopeMultiSelection = { fg = colors.text, bg = colors.surface0, style = {} },

      QuickFixLine = { bg = colors.surface1, style = {} },
    }
  end,
}

vim.cmd.colorscheme 'catppuccin-mocha'
