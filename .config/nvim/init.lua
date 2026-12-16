---@diagnostic disable: assign-type-mismatch, inject-field
local keymap = vim.keymap.set
local highlight = vim.api.nvim_set_hl

-- Basics
vim.o.breakindent = true                -- Wrapped part of any line also appears indented
vim.o.linebreak = true                  -- When wrapping text, break on word boundaries
vim.o.tabstop = 4                       -- No. of spaces that a <Tab> in the file counts for
vim.o.shiftwidth = 4                    -- No. of spaces to use for each step of (auto)indent
vim.o.inccommand = 'split'              -- Show effects of a command incrementally as you type
vim.o.undofile = true                   -- Keep an undo file (undo changes after closing)
vim.o.number = true                     -- Display every line's number
vim.o.wrap = false                      -- Disable word wrap
vim.o.scrolloff = 5                     -- Min number of screen lines to keep around the cursor
vim.o.sidescrolloff = 5                 -- Min number of columns to keep left/right of the cursor
vim.opt.lcs:append('extends:@')         -- Show marker if line extends beyond screen
vim.o.list = true                       -- Show whitespace characters and line-extend markers
vim.o.foldenable = false                -- Folds off by default
vim.o.foldmethod = 'expr'               -- Fold according to given expression (treesitter)
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.winborder = 'single'              -- Use single line for window borders
vim.opt.clipboard:append('unnamedplus') -- Use clipboard by default for yank/delete/paste
vim.opt.display:append('uhex')          -- Show hex for unprintable characters
vim.o.diffopt = vim.o.diffopt .. ',vertical,algorithm:histogram'

-- Set clipboard to OSC52 in case of ssh (copy into clipboard from remote locations)
if vim.env.SSH_TTY then
    local function paste() return { vim.split(vim.fn.getreg(''), '\n'), vim.fn.getregtype('') } end
    local osc52 = require('vim.ui.clipboard.osc52')
    vim.g.clipboard = {
        name = 'OSC 52',
        copy = { ['+'] = osc52.copy('+'), ['*'] = osc52.copy('*') },
        paste = { ['+'] = paste, ['*'] = paste },
    }
end

vim.g.mapleader = ' '
vim.g.python3_host_prog = vim.env.HOME .. '/basepython/.venv/bin/python'

-- Difference from original file
vim.api.nvim_create_user_command('DiffOrig',
    'vnew | set buftype=nofile | read ++edit # | 0d_ | diffthis | wincmd p | diffthis', {})

-- For tmux-like zooming
keymap('', '<Leader>t', ':tab split<CR>', { desc = 'Make new tab with just this window' })
keymap('', '<Leader>T', ':tabclose<CR>', { desc = 'Close tab' })

-- Search with very-magic
keymap('', '<Leader>s', ':s/\\v', { desc = 'Substitution with very-magic' })
keymap('', '<Leader>S', ':%s/\\v', { desc = 'Whole file substitution with very-magic' })

-- For clearing out last search highlight
keymap('n', '<Esc>', vim.cmd.noh, { silent = true, desc = 'Clear highlighting from last search' })

-- Undo-tree visualizer
vim.cmd.packadd('nvim.undotree')
keymap('n', 'U', require('undotree').open, { desc = 'Toggle undo tree' })

-- Directory/file diff via :DiffTool (also replaces `nvim -d` for git difftool)
vim.cmd.packadd('nvim.difftool')

-- Commands to change directory to current file's and back to global
keymap('n', '<Leader>cd', ':lcd %:p:h | pwd<CR>', { desc = 'Change directory to file' })
keymap('n', '<Leader>cD', ':exe "lcd" getcwd(-1, -1) | pwd<CR>',
    { desc = 'Change directory to global' })

-- Keymaps for browsing quickfix list
keymap('', '<Leader>q', '<cmd>copen<CR>', { desc = 'Open quickfix list' })

-- Re-parent help/man buffers from their default split into a floating window
local floatable_ft = { help = true, man = true }
vim.api.nvim_create_autocmd('BufWinEnter', {
    callback = function(args)
        if not floatable_ft[vim.bo[args.buf].filetype] then return end
        local win = vim.api.nvim_get_current_win()
        if vim.api.nvim_win_get_config(win).relative ~= '' then return end -- already a float
        vim.api.nvim_open_win(args.buf, true, {
            relative = 'editor',
            row = math.floor(0.1 * vim.o.lines),
            col = math.floor(0.1 * vim.o.columns),
            height = math.floor(0.8 * vim.o.lines),
            width = math.floor(0.8 * vim.o.columns),
        })
        vim.api.nvim_win_close(win, true)
        keymap('n', '<Esc>', vim.cmd.q, { buf = args.buf, silent = true, desc = 'Close popup' })
    end,
})

-- Set wrap only for certain file types
local wrap_ft = { 'text', 'markdown' }
vim.api.nvim_create_autocmd('FileType',
    { callback = function(e) vim.wo.wrap = vim.list_contains(wrap_ft, e.match) end })

-- Plugins
vim.loader.enable()                          -- Cache byte-compiled Lua modules for faster startup
vim.api.nvim_create_autocmd('PackChanged', { -- Update treesitter parsers along with the plugin
    callback = function(ev)
        if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
            require('nvim-treesitter').update():wait(300000) -- Sync, so headless `+qa` can't cut it short
        end
    end,
})

local function gh(repo, version) return { src = 'https://github.com/' .. repo, version = version } end
vim.pack.add {
    gh('christoomey/vim-tmux-navigator'),              -- Navigate between tmux panes and vim splits seamlessly
    gh('nvim-mini/mini.nvim', vim.version.range('*')), -- Icons, vim.ui.input, indent scope, git diff
    gh('kylechui/nvim-surround'),                      -- Surround textobjects (ys/ys, ds, cs)
    gh('stevearc/oil.nvim'),                           -- Directory browser
    gh('nvim-lualine/lualine.nvim'),                   -- Better status line
    gh('ibhagwan/fzf-lua'),                            -- Vim bindings for fzf
    gh('tpope/vim-fugitive'),                          -- Git usage integration
    gh('saghen/blink.cmp', vim.version.range('1.*')),  -- Autocomplete
    gh('folke/which-key.nvim'),                        -- Keymap helper
    gh('nvim-treesitter/nvim-treesitter', 'main'),     -- Language syntax parsing
    gh('nvim-treesitter/nvim-treesitter-textobjects', 'main'),
    gh('mfussenegger/nvim-dap'),                       -- Debug adapter protocol
    gh('nvim-neotest/nvim-nio'),
    gh('rcarriga/nvim-dap-ui'),                        -- Frontend for nvim-dap
    gh('mason-org/mason.nvim'),                        -- Package manager for LSP
    gh('neovim/nvim-lspconfig'),
    gh('mason-org/mason-lspconfig.nvim'),              -- Configs for LSP servers
    gh('zbirenbaum/copilot.lua'),                      -- Github copilot support
    gh('folke/sidekick.nvim'),                         -- Next edit suggestion + LLM Chat
    gh('folke/lazydev.nvim'),                          -- Editing neovim config itself
}
-- Delete plugins no longer listed above (vim.pack has no `clean`)
local inactive = vim.iter(vim.pack.get(nil, { info = false }))
    :filter(function(p) return not p.active end):map(function(p) return p.spec.name end):totable()
if #inactive > 0 then vim.pack.del(inactive) end

require('mini.icons').setup()        -- Icons for lualine, fzf, etc.
MiniIcons.mock_nvim_web_devicons()   -- Required for lualine

require('mini.input').setup()        -- Better vim.ui.input()

require('mini.indentscope').setup()  -- Indent textobjects (ii/ai) and motions ([i/]i)
vim.g.miniindentscope_disable = true -- Only disables drawing the scope line

require('mini.diff').setup()         -- Git changes while editing
keymap('n', '<Leader>d', MiniDiff.toggle_overlay, { desc = 'Toggle diff overlay' })

require('oil').setup { delete_to_trash = true }
keymap('n', '-', require('oil').open, { desc = 'Open parent directory' })

require('lualine').setup { options = { theme = 'nord' } }

require('mason').setup()
require('mason-lspconfig').setup { ensure_installed = { 'clangd', 'pyrefly', 'ruff', 'lua_ls', 'jsonls', 'tombi' } }

require('lazydev').setup()

do
    local fzf = require('fzf-lua')
    keymap('', '<Leader>f', fzf.files, { desc = 'Fzf files' })
    keymap('', '<Leader>l', fzf.live_grep, { desc = 'Fzf live grep' })
    keymap('', '<Leader>b', fzf.buffers, { desc = 'Fzf Buffers' })
    keymap('', '<Leader>j', fzf.jumps, { desc = 'Fzf Jumps' })
    keymap('', '<Leader>/', fzf.lgrep_curbuf, { desc = 'Fzf-based buffer search' })
    keymap('', '<Leader>h', fzf.help_tags, { desc = 'Fzf-based help search' })
    fzf.setup { keymap = { fzf = { ['ctrl-q'] = 'select-all+accept' } } } -- Send results to quickfix
    fzf.register_ui_select()                                              -- Use fzf for vim.ui.select
    vim.api.nvim_create_autocmd('FileType', {                             -- Open quickfix only in fzf
        pattern = 'qf',
        callback = vim.schedule_wrap(function() vim.cmd('cclose | FzfLua quickfix') end),
    })
end

-- vim-fugitive (Modify `rf` to use `--committer-date-is-author-date`)
vim.api.nvim_create_autocmd('User', {
    pattern = { 'FugitiveIndex', 'FugitivePager', 'FugitiveObject' },
    callback = function()
        local rf_map = vim.fn.maparg('rf', 'n', false, true)
        if not rf_map.rhs then return end -- No mapping found, nothing to do
        rf_map.rhs = rf_map.rhs:gsub(' rebase ', ' rebase --committer-date-is-author-date ')
        vim.fn.mapset(rf_map)
    end,
})

require('blink.cmp').setup {
    keymap = {
        preset = 'none',
        ['<C-CR>'] = { 'show', 'select_and_accept' },
        ['<Tab>'] = { 'select_next', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'fallback' },
    },
    completion = {
        documentation = { auto_show = true },
        list = { selection = { preselect = false } },
    },
    cmdline = {
        keymap = { preset = 'inherit' },
        completion = {
            menu = { auto_show = true },
            list = { selection = { preselect = false } },
        },
    },
    sources = {
        default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
        providers = {
            lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
        },
    },
}

require('which-key').setup { spec = {
    { '<Leader>a', group = 'AI chat' },
    { '<Leader>]', group = 'Swap with next' },
    { '<Leader>[', group = 'Swap with previous' },
    { '<BS>',      group = 'Debugging' },
    { 'gr',        group = 'LSP' },
    { '<Leader>c', group = 'Change working dir' },
} }
keymap('n', '<Leader>?', function() require('which-key').show { global = false } end,
    { desc = 'Buffer Local Keymaps (which-key)' })

require('nvim-treesitter').install { 'bash', 'cpp', 'lua', 'python', 'rust', 'vim', 'vimdoc' }
vim.api.nvim_create_autocmd('FileType', {
    callback = function()
        if pcall(vim.treesitter.start) then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

do
    local ts_select = require('nvim-treesitter-textobjects.select').select_textobject
    local ts_swap = require('nvim-treesitter-textobjects.swap')
    local swap_type = { a = '.inner', f = '.outer', c = '.outer' }
    for k, v in pairs({ a = 'parameter', f = 'function', c = 'class' }) do
        local vo = '@' .. v .. '.outer'
        local vi = '@' .. v .. '.inner'
        keymap({ 'x', 'o' }, 'a' .. k, function() ts_select(vo) end, { desc = 'Around ' .. v })
        keymap({ 'x', 'o' }, 'i' .. k, function() ts_select(vi) end, { desc = 'Inside ' .. v })
        local sw = '@' .. v .. swap_type[k]
        keymap('n', '<Leader>]' .. k, function() ts_swap.swap_next(sw) end, { desc = 'Swap next ' .. v })
        keymap('n', '<Leader>[' .. k, function() ts_swap.swap_previous(sw) end, { desc = 'Swap prev ' .. v })
    end
end

do
    local dap = require('dap')
    dap.adapters.python = { type = 'executable', command = 'debugpy-adapter' }
    dap.configurations.python = { {
        -- nvim-dap options
        type = 'python', -- this links to the adapter definition: `dap.adapters.python`
        request = 'launch',
        name = 'Launch file',
        -- debugpy options, see https://github.com/microsoft/debugpy/wiki/Debug-configuration-settings
        program = '${file}', -- This configuration will launch the current file if used.
        args = function()
            local infile = vim.fn.input('Arguments file: ')
            return infile == '' and {} or vim.fn.readfile(infile)
        end,
        pythonPath = function() return vim.fn.exepath('python3') end,
    } }
    keymap('', '<BS>c', dap.continue, { desc = 'Continue debugging' })
    keymap('', '<BS>n', dap.step_over, { desc = 'Step over' })
    keymap('', '<BS>s', dap.step_into, { desc = 'Step into' })
    keymap('', '<BS>r', dap.step_out, { desc = 'Step out' })
    keymap('', '<BS>u', dap.run_to_cursor, { desc = 'Run to cursor' })
    keymap('', '<BS>b', dap.toggle_breakpoint, { desc = 'Toggle breakpoint' })
    keymap('', '<BS>R', dap.repl.open, { desc = 'Open REPL' })
    keymap('', '<BS>l', dap.list_breakpoints, { desc = 'Browse breakpoints' })
    keymap('', '<BS>B', function()
        vim.ui.input({ prompt = 'Breakpoint condition: ' }, dap.set_breakpoint)
    end, { desc = 'Conditional breakpoint' })
    keymap('', '<BS>q', dap.terminate, { desc = 'Terminate debugging' })

    dap.adapters.socket = function(cb, cfg) cb { type = 'server', port = cfg.port } end
    keymap('', '<BS>A', function()
        dap.run {
            name = 'Attach to running process',
            type = 'socket',
            request = 'attach',
            port = tonumber(vim.fn.input('Port: ')),
        }
    end, { desc = 'DAP attach to running process' })

    local dapui = require('dapui')
    dapui.setup()
    keymap('', '<BS>w', dapui.toggle, { desc = 'Toggle debug UI' })
    dap.listeners.before.attach.dapui_config = dapui.open
    dap.listeners.before.launch.dapui_config = dapui.open
    dap.listeners.before.event_terminated.dapui_config = dapui.close
end

require('copilot').setup {
    suggestion = {
        auto_trigger = true,
        keymap = { accept = '<End>', accept_word = '<M-f>', prev = '<M-Up>', next = '<M-Down>' },
    },
    panel = { enabled = false },
    filetypes = { text = false },
}

require('sidekick').setup {
    cli = { mux = { enabled = true } },
    -- No next-edit-suggestions in diff mode or plaintext
    nes = { enabled = function(buf) return not vim.wo.diff and vim.bo[buf].filetype ~= 'text' end },
}
keymap('n', '<Leader>aa', ':Sidekick cli toggle<cr>', { desc = 'Toggle AI chat' })
keymap('n', '<Leader>as', ':Sidekick cli select<cr>', { desc = 'Select AI model' })
keymap('n', '<Leader>af', ':Sidekick cli send msg="{file}"<cr>', { desc = 'Send File' })
keymap('', '<Leader>at', ':Sidekick cli send msg="{this}"<cr>', { desc = 'Send This' })
keymap('', '<Leader>ap', ':Sidekick cli prompt<cr>', { desc = 'AI Prompt' })
keymap('n', '<Tab>', -- if there is a next edit, jump to it, otherwise apply it if any
    function() if not require('sidekick').nes_jump_or_apply() then return '<Tab>' end end,
    { expr = true, desc = 'Goto/Apply Next Edit Suggestion' })


-- Keybindings and default changes on attaching LSP
vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
        assert(client.server_capabilities, 'LSP client has no server capabilities')

        -- Server-specific: disable ruff's hover in favor of pyrefly
        if client.name == 'ruff' then client.server_capabilities.hoverProvider = false end

        local function map_to(key, method, cmd)
            if client:supports_method('textDocument/' .. method) then
                keymap('', 'gr' .. key, cmd, { silent = true, buf = args.buf, desc = 'LSP ' .. method })
            end
        end

        map_to('f', 'formatting', function()
            -- TODO(neovim/neovim/24168): Replace below with 2 lines using vim.lsp.buf.code_action
            for _, action in ipairs({ 'source.fixAll', 'source.organizeImports' }) do
                local params = vim.lsp.util.make_range_params(nil, client.offset_encoding)
                params.context = { only = { action }, diagnostics = {} }
                local result = client:request_sync('textDocument/codeAction', params, 1000, args.buf)
                for _, r in ipairs((result or {}).result or {}) do
                    if not (r.command or r.edit) then
                        r = assert(client:request_sync('codeAction/resolve', r, 1000, args.buf)).result
                    end
                    if r.edit then
                        vim.lsp.util.apply_workspace_edit(r.edit, client.offset_encoding)
                    elseif r.command then
                        local r_command = type(r.command) == 'table' and r.command or r
                        client:request_sync('workspace/executeCommand', r_command, 1000, args.buf)
                    end
                    vim.lsp._changetracking.flush(client, args.buf)
                end
            end
            vim.lsp.buf.format()
        end)

        local buf = { bufnr = args.buf }
        map_to('h', 'inlayHint',
            function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(buf), buf) end)

        map_to('c', 'codeLens',
            function() vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled(buf), buf) end)
    end,
})

-- Disable displaying 'HINT' diagnostics + show virtual_text by default
local dfilter = { severity = { min = vim.diagnostic.severity.INFO } }
vim.diagnostic.config { virtual_text = dfilter, signs = dfilter }

-- Custom LSP configurations
vim.lsp.config('clangd', { cmd = { 'clangd', '--clang-tidy', '--header-insertion=never' } })

-- Because default clang-format settings, as well as my zshrc, have 2 spaces
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'c', 'cpp', 'zsh' },
    callback = function(_) vim.bo.ts, vim.bo.sw, vim.bo.expandtab = 2, 2, true end,
})

-- Colorscheme
vim.lsp.semantic_tokens.enable(false)

-- Colorscheme - Editor elements
highlight(0, 'DiagnosticError', { ctermfg = 9, fg = '#ff8888' })
highlight(0, 'DiagnosticHint', { ctermfg = 7, fg = 'NvimLightGrey3' })
highlight(0, 'Changed', { ctermfg = 11, fg = 'NvimLightYellow' }) -- For mini.diff

-- Colorscheme - Diff
highlight(0, 'DiffDelete', { ctermbg = 1, ctermfg = 0, bg = 'NvimDarkRed', fg = 'DarkRed' })
highlight(0, 'DiffAdd', { ctermbg = 2, ctermfg = 0, bg = 'NvimDarkGreen' })
highlight(0, 'DiffChange', { ctermbg = 11, ctermfg = 0, bg = 'NvimDarkYellow' })
highlight(0, 'DiffText', { ctermbg = 3, ctermfg = 0, bg = '#bb8800', fg = 'NvimDarkGrey1' })

-- Colorscheme - Plaintext/identifiers
highlight(0, 'Identifier', { ctermfg = 15, fg = 'fg' })
highlight(0, 'Function', { link = 'Identifier' })
highlight(0, '@constructor', { link = 'Function' })
highlight(0, '@string.yaml', { link = 'Identifier' })

-- Colorscheme - Particular syntax
highlight(0, 'PreProc', { ctermfg = 10, fg = 'NvimLightGreen' })
highlight(0, 'String', { ctermfg = 13, fg = 'LightMagenta' })
highlight(0, 'Comment', { ctermfg = 3, cterm = { italic = true }, fg = '#ddaaaa', italic = true })
highlight(0, '@variable.builtin', { ctermfg = 14, fg = 'NvimLightCyan' })
highlight(0, '@string.documentation', { ctermfg = 13, cterm = { italic = true }, fg = '#ee99bb' })
highlight(0, '@comment.documentation', { link = '@string.documentation' })

-- Link all hl groups ending in '.builtin' to '@variable.builtin'
for group in pairs(vim.api.nvim_get_hl(0, {})) do
    if vim.endswith(group, '.builtin') and group ~= '@variable.builtin' then
        highlight(0, group, { link = '@variable.builtin' })
    end
end

-- Colorscheme - Generic syntax terms
highlight(0, 'Special', { ctermfg = 12, fg = '#aaccff' })
for _, v in ipairs({ 'Statement', 'Number', 'Boolean', 'Delimiter', 'Operator', 'Include' }) do
    highlight(0, v, { link = 'Special' })
end
