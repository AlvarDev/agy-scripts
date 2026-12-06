-- ==========================================================================
--  1. CORE SETTINGS (VIM OPTIONS)
-- ==========================================================================
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = true     -- Show relative line numbers (helpful for jumps)
vim.opt.mouse = 'a'               -- Enable mouse support in all modes
vim.opt.clipboard = 'unnamedplus'    -- Sync clipboard with system clipboard (copy/paste from Mac)
vim.opt.tabstop = 4               -- Number of spaces a tab counts for
vim.opt.shiftwidth = 4            -- Number of spaces for autoindent
vim.opt.expandtab = true          -- Convert tabs to spaces
vim.opt.smartindent = true        -- Insert indents automatically
vim.opt.ignorecase = true         -- Case-insensitive search
vim.opt.smartcase = true          -- Case-sensitive search if capital letter used
vim.opt.hlsearch = true           -- Highlight search results
vim.opt.termguicolors = true      -- Enable 24-bit RGB colors
vim.opt.guifont = "Monaco:h12"    -- Native font fallback for GUI clients
vim.opt.path:append('**')         -- Search all subdirectories recursively when using :find
vim.opt.foldmethod = 'indent'     -- Fold based on code indentation levels
vim.opt.foldlevel = 99            -- Start with all folds expanded (open)
vim.opt.splitright = true         -- Vertically split to the right
vim.opt.splitbelow = true         -- Horizontally split below
vim.opt.autoread = true           -- Automatically reload files changed outside Neovim

-- Automatically trigger checktime to reload files when they change on disk
vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "CursorHoldI", "FocusGained" }, {
  command = "if mode() != 'c' | checktime | endif",
  pattern = { "*" },
})


-- Map leader key to Space
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Clear search highlights with Esc in normal mode
vim.keymap.set('n', '<Esc>', ':nohlsearch<CR>', { silent = true })

-- ==========================================================================
--  NATIVE MATERIAL OCEAN THEME (AlvarDev iTerm2 Parity)
-- ==========================================================================
vim.opt.background = 'dark'
vim.cmd('highlight clear')
if vim.fn.exists('syntax_on') == 1 then
  vim.cmd('syntax reset')
end
vim.g.colors_name = 'material-ocean'

-- Core Editor Canvas & Chrome
vim.api.nvim_set_hl(0, 'Normal',       { fg = '#8f93a2', bg = '#141414' })
vim.api.nvim_set_hl(0, 'NormalNC',     { fg = '#8f93a2', bg = '#141414' })
vim.api.nvim_set_hl(0, 'CursorLine',   { bg = '#1a1a1a' })
vim.api.nvim_set_hl(0, 'CursorLineNr', { fg = '#ffcb6b', bold = true })
vim.api.nvim_set_hl(0, 'LineNr',       { fg = '#546e7a' })
vim.api.nvim_set_hl(0, 'Visual',       { bg = '#1f2233' })
vim.api.nvim_set_hl(0, 'SignColumn',   { bg = '#141414' })
vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#262626' })
vim.api.nvim_set_hl(0, 'StatusLine',   { fg = '#8f93a2', bg = '#1a1a1a' })
vim.api.nvim_set_hl(0, 'StatusLineNC', { fg = '#546e7a', bg = '#141414' })
vim.api.nvim_set_hl(0, 'Pmenu',        { fg = '#8f93a2', bg = '#1a1a1a' })
vim.api.nvim_set_hl(0, 'PmenuSel',     { fg = '#82aaff', bg = '#1f2233', bold = true })

-- Material Ocean Syntax Mapping (Scheme A: Purple Keywords & Distinct Functions)
vim.api.nvim_set_hl(0, 'Comment',               { fg = '#6f8292', italic = true })
vim.api.nvim_set_hl(0, 'Constant',              { fg = '#ffcb6b' })
vim.api.nvim_set_hl(0, 'String',                { fg = '#8fb594' }) -- Soft Sage
vim.api.nvim_set_hl(0, 'pythonDocstring',       { fg = '#729184', italic = true })
vim.api.nvim_set_hl(0, '@string.documentation', { fg = '#729184', italic = true })
vim.api.nvim_set_hl(0, 'Identifier',            { fg = '#ff5370' }) -- Coral red (YAML/Terraform keys)
vim.api.nvim_set_hl(0, 'Function',              { fg = '#82aaff' }) -- Ocean Blue function names
vim.api.nvim_set_hl(0, 'Statement',             { fg = '#c792ea' }) -- Soft Purple keywords (class, def, if, return)
vim.api.nvim_set_hl(0, 'Type',                  { fg = '#89ddff' }) -- Cyan types & classes
vim.api.nvim_set_hl(0, 'Special',               { fg = '#ff5370' })

-- Easy window navigation (jump between tree and code easily)
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Go to Left Window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Go to Right Window' })

-- ==========================================================================
--  2. NATIVE FILE EXPLORER (NETRW)
-- ==========================================================================
vim.g.netrw_banner = 0            -- Hide the help banner at the top
vim.g.netrw_liststyle = 3         -- Use tree-style view
vim.g.netrw_winsize = 25          -- Width is 25% of the window
vim.g.netrw_browse_split = 0      -- Open files in the same window (or target window if netrw_chgwin is set)
vim.g.netrw_altv = 1              -- Split vertically

-- Helper function to maintain standard window proportions
local function adjust_layout()
  local total_cols = vim.o.columns
  local tree_width = math.max(math.floor(total_cols * 0.15), 18) -- 15% of width, min 18 columns (narrower tree)
  local term_width = math.max(math.floor(total_cols * 0.50), 40) -- 50% of width, min 40 columns
  
  local netrw_win = nil
  local term_win = nil
  
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    local ft = vim.bo[buf].filetype
    local bt = vim.bo[buf].buftype
    if ft == 'netrw' then
      netrw_win = win
    elseif bt == 'terminal' then
      term_win = win
    end
  end
  
  if netrw_win then
    vim.api.nvim_win_set_width(netrw_win, tree_width)
  end
  if term_win then
    vim.api.nvim_win_set_width(term_win, term_width)
  end
end

-- Toggle file explorer with Space + e and enforce proper layout widths
vim.keymap.set('n', '<leader>e', function()
  vim.cmd('Lexplore')
  adjust_layout()
end, { silent = true, desc = 'Toggle File Tree' })

-- If Neovim is opened with a directory (e.g. "nvim ."), open tree on left, editor middle, terminal far-right
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    -- Check if the first argument passed to nvim is a directory
    if vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
      -- Close the netrw buffer that opened in the main window
      vim.cmd('bwipeout')
      -- Open Netrw on the left side
      vim.cmd('Lexplore')
      -- Move to the editor window on the right
      vim.cmd('wincmd l')
      -- Split the right window vertically and open a terminal on the far right
      vim.cmd('vsplit | terminal')
      -- Disable line numbers, relative numbers, and sign column in terminal window
      vim.wo.number = false
      vim.wo.relativenumber = false
      vim.wo.signcolumn = 'no'
      -- Force Netrw to always open selected files in Window 2 (the middle editor panel)
      vim.g.netrw_chgwin = 2
      -- Apply our layout widths
      adjust_layout()
      -- Move cursor focus back to the Netrw tree on the far left (Window 1)
      vim.cmd('1wincmd w')
    end
  end,
})

-- Automatically adjust sizes if the terminal emulator window is resized
vim.api.nvim_create_autocmd('VimResized', {
  callback = adjust_layout,
})

-- Auto-command to set up keys ONLY inside the Netrw file explorer buffer
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'netrw',
  callback = function()
    -- Map 'P' to open the file and immediately jump back to the tree window
    vim.keymap.set('n', 'P', '<CR><C-w>h', { buffer = true, remap = true, silent = true, desc = 'Preview file in editor' })
    -- Override Netrw's default <C-l> mapping (refresh directory) to navigate to the right window
    vim.keymap.set('n', '<C-l>', '<C-w>l', { buffer = true, remap = true, silent = true, desc = 'Go to Right Window' })
    -- Force <CR> to open files in Window 2 (the middle editor panel)
    vim.keymap.set('n', '<CR>', ':let g:netrw_chgwin=2<CR><Plug>NetrwLocalBrowseCheck', { buffer = true, remap = true, silent = true, desc = 'Open file in editor panel' })
  end,
})

-- ==========================================================================
--  3. NATIVE AUTO-COMPLETION (Buffer-only)
-- ==========================================================================
-- Configure completion popup behavior
vim.opt.completeopt = { 'menu', 'menuone', 'noselect' }

-- Auto-trigger autocomplete as you type using words in active files
vim.api.nvim_create_autocmd('InsertCharPre', {
  pattern = '*',
  callback = function()
    -- Only trigger completion if typing a letter
    if vim.fn.pumvisible() == 0 and vim.v.char:match('%a') then
      vim.schedule(function()
        -- Trigger native buffer-word completion
        vim.fn.feedkeys(vim.api.nvim_replace_termcodes('<C-n>', true, false, true), 'n')
      end)
    end
  end,
})

-- Map Tab to navigate completion popup if visible
vim.keymap.set('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
end, { expr = true })
vim.keymap.set('i', '<S-Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true })

-- ==========================================================================
--  4. NATIVE FLOATING GIT MODALS (Space + g + d / s / l)
-- ==========================================================================
vim.api.nvim_set_hl(0, 'diffAdded',   { fg = '#8fb594' }) -- Soft Sage
vim.api.nvim_set_hl(0, 'diffRemoved', { fg = '#ff5370' }) -- Coral Red
vim.api.nvim_set_hl(0, 'diffLine',    { fg = '#82aaff', bold = true })

local function open_git_modal(title, cmd, ft)
  local output = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    vim.notify(table.concat(output, '\n'), vim.log.levels.WARN)
    return
  end
  if #output == 0 then
    output = { '(no output)' }
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, output)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  if ft then vim.bo[buf].filetype = ft end

  local width = math.floor(vim.o.columns * 0.86)
  local height = math.floor(vim.o.lines * 0.82)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = ' ' .. title .. ' ',
    title_pos = 'center',
  })
  vim.wo[win].cursorline = true

  local function close()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end
  vim.keymap.set('n', 'q', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, silent = true })
end

vim.keymap.set('n', '<leader>gd', function() open_git_modal('Git Diff',   { 'git', 'diff' }, 'diff') end, { silent = true, desc = 'Git Diff Modal' })
vim.keymap.set('n', '<leader>gs', function() open_git_modal('Git Status', { 'git', 'status' }, 'git') end, { silent = true, desc = 'Git Status Modal' })
vim.keymap.set('n', '<leader>gl', function() open_git_modal('Git Log',    { 'git', 'log', '--oneline', '--graph', '--decorate', '-n', '40' }, 'git') end, { silent = true, desc = 'Git Log Modal' })

-- ==========================================================================
--  5. INTEGRATED TERMINAL HELPERS
-- ==========================================================================
-- Easy way to exit terminal insert mode with Esc
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { desc = 'Exit terminal mode' })

-- Easy window navigation directly from terminal insert mode
vim.keymap.set('t', '<C-h>', [[<C-\><C-n><C-w>h]], { desc = 'Go to Left Window' })
vim.keymap.set('t', '<C-l>', [[<C-\><C-n><C-w>l]], { desc = 'Go to Right Window' })

-- Automatically enter terminal insert mode when focusing a terminal buffer
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'WinEnter' }, {
  pattern = 'term://*',
  callback = function()
    vim.cmd('startinsert')
  end,
})

-- Configure terminal appearance (disable line numbers, relative numbers, and sign column)
vim.api.nvim_create_autocmd('TermOpen', {
  pattern = '*',
  callback = function()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = 'no'
  end,
})

-- ==========================================================================
--  6. MARKDOWN RENDERING (render-markdown.nvim v8.15.0)
-- ==========================================================================
vim.g.render_markdown_config = {
  latex = { enabled = false }, -- never invoke external LaTeX converters
  log_level = 'off',           -- avoid writing debug logs to disk
}

-- Native Markdown Heading Outline popup (Space + o inside .md buffers)
local function open_markdown_outline()
  local src_win = vim.api.nvim_get_current_win()
  local src_buf = vim.api.nvim_get_current_buf()
  local cur_line = vim.api.nvim_win_get_cursor(src_win)[1]
  local lines = vim.api.nvim_buf_get_lines(src_buf, 0, -1, false)

  local headings, items, in_fence, initial_idx = {}, {}, false, 1
  for i, line in ipairs(lines) do
    if line:match('^%s*```') or line:match('^%s*~~~') then
      in_fence = not in_fence
    elseif not in_fence then
      local hashes, title = line:match('^(#+)%s+(.+)$')
      if hashes then
        local indent = string.rep('  ', #hashes - 1)
        table.insert(headings, i)
        table.insert(items, string.format('%s%s', indent, title))
        if i <= cur_line then initial_idx = #headings end
      end
    end
  end

  if #headings == 0 then
    vim.notify('No Markdown headings found', vim.log.levels.INFO)
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, items)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'

  local width = math.min(60, math.max(30, math.floor(vim.o.columns * 0.5)))
  local height = math.min(#items, math.max(5, math.floor(vim.o.lines * 0.6)))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = ' Outline ',
    title_pos = 'center',
  })
  vim.wo[win].cursorline = true
  vim.api.nvim_win_set_cursor(win, { initial_idx, 0 })

  local function close()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end
  vim.keymap.set('n', 'q', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<CR>', function()
    local target = headings[vim.api.nvim_win_get_cursor(win)[1]]
    close()
    if target and vim.api.nvim_win_is_valid(src_win) then
      vim.api.nvim_set_current_win(src_win)
      vim.api.nvim_win_set_cursor(src_win, { target, 0 })
      vim.cmd('normal! zz')
    end
  end, { buffer = buf, silent = true })
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(ev)
    vim.keymap.set('n', '<leader>o', open_markdown_outline, { buffer = ev.buf, silent = true, desc = 'Markdown Outline' })
  end,
})

-- ==========================================================================
--  7. FULL-SCREEN READING / ZEN MODAL (Space + z)
-- ==========================================================================
local zen_win, zen_src_win = nil, nil

local function zen_dimensions()
  local width = math.floor(vim.o.columns * 0.92)
  local height = math.floor(vim.o.lines * 0.90)
  return {
    relative = 'editor',
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.floor((vim.o.columns - width) / 2),
  }
end

local function toggle_zen_modal()
  if zen_win and vim.api.nvim_win_is_valid(zen_win) then
    local pos = vim.api.nvim_win_get_cursor(zen_win)
    vim.api.nvim_win_close(zen_win, true)
    zen_win = nil
    if zen_src_win and vim.api.nvim_win_is_valid(zen_src_win) then
      vim.api.nvim_set_current_win(zen_src_win)
      pcall(vim.api.nvim_win_set_cursor, zen_src_win, pos)
    end
    zen_src_win = nil
    return
  end

  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= '' or vim.bo[buf].filetype == 'netrw' then return end

  zen_src_win = vim.api.nvim_get_current_win()
  local pos = vim.api.nvim_win_get_cursor(zen_src_win)
  local name = vim.fn.expand('%:t')
  local cfg = vim.tbl_extend('force', zen_dimensions(), {
    border = 'rounded',
    title = name ~= '' and (' ' .. name .. ' ') or ' Zen ',
    title_pos = 'center',
    zindex = 40, -- stays below Outline (default zindex 50)
  })
  zen_win = vim.api.nvim_open_win(buf, true, cfg)
  vim.wo[zen_win].wrap = true
  vim.wo[zen_win].linebreak = true
  vim.wo[zen_win].number = false
  vim.wo[zen_win].relativenumber = false
  pcall(vim.api.nvim_win_set_cursor, zen_win, { math.max(1, pos[1]), pos[2] })
end

vim.keymap.set('n', '<leader>z', toggle_zen_modal, { silent = true, desc = 'Toggle Full-Screen Zen Modal' })
vim.api.nvim_create_autocmd('VimResized', {
  callback = function()
    if zen_win and vim.api.nvim_win_is_valid(zen_win) then
      vim.api.nvim_win_set_config(zen_win, zen_dimensions())
    end
  end,
})

-- ==========================================================================
--  8. CHEATSHEET MODAL (Space + ?)
-- ==========================================================================
local cheatsheet_lines = {
  '# Neovim Quick Reference',
  '',
  '## Custom Shortcuts',
  '',
  '| Shortcut | Action |',
  '| :--- | :--- |',
  '| `Space + e` | Toggle file tree (Netrw) |',
  '| `P` *(in tree)* | Preview file in editor, stay in tree |',
  '| `Ctrl + h` / `Ctrl + l` | Jump left / right window (works in terminal) |',
  '| `Space + z` | Toggle full-screen Zen reading modal |',
  '| `Space + o` | Markdown heading outline *(in `.md` files)* |',
  '| `Space + m` | Quick `.md` file picker (`Enter` open · `z` open in Zen) |',
  '| `Space + g + d` / `s` / `l` | Floating Git `diff` / `status` / `log` |',
  '| `Space + ?` | Open this cheatsheet |',
  '| `:RenderMarkdown toggle` | Toggle Markdown rendering on/off |',
  '| `Esc` | Clear search highlight / exit terminal mode |',
  '',
  '## Core Vim Reference',
  '',
  '| Category | Keys |',
  '| :--- | :--- |',
  '| **Save / Quit** | `:w` save · `:wa` save all · `:q` quit · `:q!` force quit · `:wq` / `ZZ` save & quit |',
  '| **Editing** | `u` undo · `Ctrl+r` redo · `dd` cut line · `yy` copy line · `p`/`P` paste · `r` replace char |',
  '| **Navigation** | `w`/`b` word · `0`/`$` line start/end · `gg`/`G` top/bottom · `45G` line 45 |',
  '| **Search** | `/text` search · `n`/`N` next/prev · `:%s/old/new/gc` replace with confirm |',
  '| **Splits & Tabs** | `:vsp` vertical · `:sp` horizontal · `Ctrl+w w` cycle · `:tabnew` · `gt`/`gT` tabs |',
  '| **Folding** | `za` toggle · `zc` close · `zo` open · `zM` close all · `zR` open all |',
}

local function open_cheatsheet_modal()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, cheatsheet_lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].filetype = 'markdown'

  local width = math.floor(vim.o.columns * 0.90)
  local height = math.floor(vim.o.lines * 0.88)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = ' Cheatsheet (q / Esc to close) ',
    title_pos = 'center',
  })
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true

  local function close()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end
  vim.keymap.set('n', 'q', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, silent = true })
end

vim.keymap.set('n', '<leader>?', open_cheatsheet_modal, { silent = true, desc = 'Open Cheatsheet Modal' })

-- ==========================================================================
--  9. QUICK MARKDOWN FILE PICKER (Space + m)
-- ==========================================================================
local md_ignore = { ['.git'] = true, ['node_modules'] = true, ['.venv'] = true, ['vendor'] = true, ['dist'] = true, ['build'] = true }

local function open_markdown_picker()
  local cwd = vim.fn.getcwd()
  local src_win = vim.api.nvim_get_current_win()
  local files = {}

  local function scan(dir)
    for name, kind in vim.fs.dir(dir) do
      if not md_ignore[name] then
        local full = dir .. '/' .. name
        if kind == 'directory' then
          scan(full)
        elseif kind == 'file' and name:match('%.md$') then
          table.insert(files, full:sub(#cwd + 2))
        end
      end
    end
  end
  pcall(scan, cwd)
  table.sort(files)

  if #files == 0 then
    vim.notify('No .md files found in ' .. cwd, vim.log.levels.INFO)
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, files)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'

  local width = math.min(90, math.max(40, math.floor(vim.o.columns * 0.70)))
  local height = math.min(#files + 1, math.max(6, math.floor(vim.o.lines * 0.65)))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = string.format(' Markdown Files (%d) — Enter: open · z: Zen ', #files),
    title_pos = 'center',
  })
  vim.wo[win].cursorline = true

  local function close()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end
  local function find_editor_win()
    local function is_editor(w)
      if not w or not vim.api.nvim_win_is_valid(w) then return false end
      if vim.api.nvim_win_get_config(w).relative ~= '' then return false end
      local b = vim.api.nvim_win_get_buf(w)
      return vim.bo[b].filetype ~= 'netrw' and vim.bo[b].buftype == ''
    end
    if is_editor(src_win) then return src_win end
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if is_editor(w) then return w end
    end
    return nil
  end
  local function open_selected(in_zen)
    local rel = files[vim.api.nvim_win_get_cursor(win)[1]]
    close()
    if not rel then return end
    local target_win = find_editor_win()
    if target_win then vim.api.nvim_set_current_win(target_win) else vim.cmd('vsplit') end
    vim.cmd('edit ' .. vim.fn.fnameescape(cwd .. '/' .. rel))
    if in_zen then toggle_zen_modal() end
  end

  vim.keymap.set('n', 'q', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<Esc>', close, { buffer = buf, silent = true })
  vim.keymap.set('n', '<CR>', function() open_selected(false) end, { buffer = buf, silent = true })
  vim.keymap.set('n', 'z',    function() open_selected(true)  end, { buffer = buf, silent = true })
end

vim.keymap.set('n', '<leader>m', open_markdown_picker, { silent = true, desc = 'Quick Markdown File Picker' })
