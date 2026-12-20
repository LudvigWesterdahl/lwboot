--[[

GUIDES
:help lua-guide
html version:  https://neovim.io/doc/user/lua-guide.html

:Tutor

:help

"<space>sh" to search the doc

:checkhealth

:help option-list

:help vim.o

:help clipboard

:help hlsearch

:help vim.keymap.set()

:help confirm

Check status of plugins
:Lazy
Press ? for help and :q to close.

Update plugins
:Lazy update

:help telescope

:help telescope.setup()

:Telescope help_tags

:help telescope.builtin

:help lua-guide-autocommands

:help mapleader

Debug autocmds
You can put print("called 1") or whatever. Then type :messages to see output.
The vim.schedule wrapping is the fix for a surprising number of "my autocmd ran but the editor didn't update" bugs.

:help lsp-vs-treesitter

Inspect a plugin methods
:lua print(vim.inspect(require('blink.cmp')))

Plugin: nvim-tree
:help nvim-tree-highlight-groups
:NvimTreeHiTest

Plugin: nvim-web-devicons
:NvimWebDeviconsHiTest

Plugin telescope:
:Telescope highlights

Just running the following to figure out all highlights in a new buffer
:enew | put =execute('hi')

If you want visibility of the actual colors:
:hi<CR>

Check formatter for file
:ConformInfo

Paste in the command row of neovim
<C-r>+

Check parser for file
:lua print(vim.treesitter.get_parser(0):lang())

List of window commands
:help wincmd

Check filesize in an autocommand
if vim.fn.getfsize(args.file) > 0 then

--]]

require("abbreviations")

vim.o.guicursor = ""

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- for nvim-tree: disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = "a"
vim.o.showmode = true
vim.o.modeline = false

vim.schedule(function()
    vim.o.clipboard = "unnamedplus"
end)

vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.smartindent = true
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.cmdheight = 1
vim.o.breakindent = true
vim.o.wrap = false
vim.o.title = true
vim.o.titlestring = "nvim%{$NVIM_JDTLS_PNAME_SUFFIX} - %{fnamemodify(getcwd(), ':t')}"

vim.o.foldenable = true
vim.o.foldmethod = "manual"
vim.o.foldlevelstart = 10
vim.o.foldcolumn = "1"
vim.opt.matchpairs:append("<:>")

-- Enable undo/redo changes even after closing and reopening a file
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.o.signcolumn = "yes"

-- Decrease update time
vim.o.updatetime = 250

-- Decrease mapped sequence wait time
vim.o.timeoutlen = 1500

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
--
--  Notice listchars is set using `vim.opt` instead of `vim.o`.
--  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
--   See `:help lua-options`
--   and `:help lua-guide-options`
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

vim.o.autoread = true

-- Preview substitutions live, as you type!
vim.o.inccommand = "split"

-- Show which line your cursor is on
vim.o.cursorline = false

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 1

-- Ask if quitting before save
vim.o.confirm = true

-- Escape to disable highlights in NORMAL mode
vim.o.hlsearch = true
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Navigating between windows without C-w prefix.
vim.keymap.set("n", "<C-h>", "<C-w>h", { silent = true })
vim.keymap.set("n", "<C-j>", "<C-w>j", { silent = true })
vim.keymap.set("n", "<C-k>", "<C-w>k", { silent = true })
vim.keymap.set("n", "<C-l>", "<C-w>l", { silent = true })
vim.keymap.set("n", "<left>", '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set("n", "<right>", '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set("n", "<up>", '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set("n", "<down>", '<cmd>echo "Use j to move!!"<CR>')
vim.keymap.set("n", "n", "nzz", { desc = "nzz" })
vim.keymap.set("n", "N", "Nzz", { desc = "Nzz" })
vim.keymap.set("n", "zk", "zkzz", { desc = "zkzz" })
vim.keymap.set("n", "zj", "zjzz", { desc = "zjzz" })

-- Disables highlight when entering INSERT mode
vim.api.nvim_create_autocmd("InsertEnter", {
    callback = function()
        vim.schedule(function()
            vim.cmd("nohlsearch")
        end)
    end,
})

-- Actually trigger the disk check on common events
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
    pattern = "*",
    callback = function()
        -- Don't run while in command-line mode (would interrupt typing :commands)
        if vim.fn.mode() ~= "c" and vim.fn.bufexists(0) == 1 then
            vim.cmd("silent! checktime")
        end
    end,
    desc = "Check if file changed on disk",
})

-- Notify when a buffer reloads, so silent changes don't confuse you
vim.api.nvim_create_autocmd("FileChangedShellPost", {
    pattern = "*",
    callback = function()
        vim.notify("File changed on disk. Buffer reloaded.", vim.log.levels.WARN, { title = "autoread" })
    end,
    desc = "Notify on external file change",
})

local group_save_view = vim.api.nvim_create_augroup("SaveView", { clear = true })
vim.api.nvim_create_autocmd("BufLeave", {
    desc = "Saves window view",
    group = group_save_view,
    callback = function()
        if vim.bo.buftype ~= "" then
            return
        end
        vim.b.winview = vim.fn.winsaveview()
    end,
})
vim.api.nvim_create_autocmd("BufEnter", {
    desc = "Restores window view",
    group = group_save_view,
    callback = function()
        if vim.bo.buftype ~= "" then
            return
        end
        local v = vim.b.winview

        if v then
            vim.fn.winrestview(v)
        end
    end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    pattern = "*.java",
    desc = "Move to type when opening java file",
    callback = function(args)
        if vim.bo[args.buf].buftype ~= "" then
            return
        end
        local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
        local target = -1
        for i, line in ipairs(lines) do
            if line:find("/**", 1, true) or line:find("@", 1, true) or line:find("{", 1, true) then
                target = i
                break
            end
        end
        if target < 0 then
            return
        end

        vim.schedule(function()
            local win = vim.api.nvim_get_current_win()
            if not vim.api.nvim_win_is_valid(win) then
                return
            end

            -- bail if something (Telescope) already positioned the cursor
            local pos = vim.api.nvim_win_get_cursor(win)
            if pos[1] ~= 1 or pos[2] ~= 0 then
                return
            end

            local last = vim.api.nvim_buf_line_count(0)
            local height = vim.api.nvim_win_get_height(win)
            local so = vim.api.nvim_get_option_value("scrolloff", { win = win })
            local max_top = math.max(1, last - height + 1)
            local topline = math.min(target, max_top)
            vim.fn.winrestview({
                topline = topline,
                lnum = math.min(target + so, last),
                col = 0,
                leftcol = 0,
            })
        end)
    end,
})

-- Load templates when creating a new file
local function java_package_for(file)
    local dir = vim.fn.fnamemodify(file, ":p:h")
    local descended = {}

    while true do
        for _, sibling in ipairs(vim.fn.glob(dir .. "/*.java", false, true)) do
            if vim.fn.fnamemodify(sibling, ":p") ~= vim.fn.fnamemodify(file, ":p") then
                local first = vim.fn.readfile(sibling, "", 1)[1] or ""
                local pkg = first:match("^%s*package%s+([%w%.%_]+)%s*;")
                if pkg then
                    if #descended > 0 then
                        pkg = pkg .. "." .. table.concat(descended, ".")
                    end
                    return pkg
                end
            end
        end

        local parent = vim.fn.fnamemodify(dir, ":h")
        if parent == dir then
            return nil
        end
        table.insert(descended, 1, vim.fn.fnamemodify(dir, ":t"))
        dir = parent
    end
end

local function apply_template_new_file(file)
    local name = vim.fn.fnamemodify(file, ":t")
    if name == "D2_ASCII_PREVIEW" then
        return
    end
    -- local basename = vim.fn.fnamemodify(file, ":t:r")
    local ext = vim.fn.fnamemodify(file, ":e")
    local dir = vim.fn.stdpath("config") .. "/templates/"

    local template_file = nil
    if vim.fn.filereadable(dir .. name) == 1 then
        template_file = dir .. name
    elseif ext == "" and vim.fn.filereadable(dir .. "sh") == 1 then
        template_file = dir .. "sh"
    elseif ext ~= "" and vim.fn.filereadable(dir .. "template." .. ext) == 1 then
        template_file = dir .. "template." .. ext
    end

    if template_file then
        vim.cmd("0read " .. vim.fn.fnameescape(template_file))

        if ext == "java" then
            local basename = vim.fn.fnamemodify(file, ":t:r")
            vim.cmd("silent! %s/\\<Placeholder\\>/" .. basename .. "/gIe")

            local pkg = java_package_for(file)
            if pkg then
                vim.fn.append(0, { "package " .. pkg .. ";", "" })
            end
        end

        if ext == "s" then
            local basename = vim.fn.fnamemodify(file, ":t:r")
            vim.cmd("silent! %s/\\<TEMPLATE\\>/" .. basename .. "/gIe")
        end
    end
end
vim.api.nvim_create_autocmd("BufNewFile", {
    pattern = "*",
    callback = function(args)
        apply_template_new_file(args.file)
    end,
})

-- Diagnostic Config & Keymaps
-- See :help vim.diagnostic.Opts
vim.diagnostic.config({
    update_in_insert = false,
    severity_sort = true,
    float = { border = "rounded", source = "if_many" },
    underline = { severity = { min = vim.diagnostic.severity.HINT } },

    virtual_text = { virt_text_pos = "eol_right_align" },
    -- virtual_text = false,

    -- virtual_lines = { current_line = true},
    virtual_lines = false,

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
        on_jump = function(_, _)
            vim.diagnostic.open_float()
        end,
    },
})

vim.keymap.set("n", "<leader>qf", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })
vim.keymap.set("n", "<leader>ql", vim.diagnostic.open_float, { desc = "Open diagnostic line" })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

vim.keymap.set("n", "<leader>bd", function()
    local cur = vim.api.nvim_get_current_buf()
    local alt = vim.fn.bufnr("#")
    if alt ~= -1 and alt ~= cur and vim.fn.buflisted(alt) == 1 then
        vim.api.nvim_set_current_buf(alt)
    else
        vim.cmd("bprevious")
    end
    if vim.api.nvim_get_current_buf() == cur then
        vim.cmd("enew")
    end
    vim.api.nvim_buf_delete(cur, { force = false })
end, { desc = "Delete buffer" })

vim.keymap.set("n", "<leader>bD", function()
    local cur = vim.api.nvim_get_current_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        -- Removed vim.api.nvim_buf_is_loaded(buf) since modifying arglist lists them.
        if buf ~= cur and vim.bo[buf].buflisted and not vim.bo[buf].modified then
            vim.api.nvim_buf_delete(buf, { force = false })
        end
    end
end, { desc = "Delete all buffers except current (keeps modified)" })

vim.keymap.set("n", "<leader>fr", function()
    local old = vim.fn.input("Old: ")
    if old == nil or old == "" then
        return
    end
    local new = vim.fn.input("New: ")
    if new == nil then
        return
    end

    local cmd = string.format(".,$s/%s/%s/gc", old, new)
    vim.cmd(cmd)
end, { desc = "Substitute in range (prompt with / as separator)" })

-- Example how to get input from user and execute arbitrary command.
-- vim.keymap.set("n", "<leader>hello", function()
--     local count = tonumber(vim.fn.input("Num lines (including current): "))
--     if not count or count < 1 then
--         print("\nInvalid count")
--         return
--     end
--     local seq = vim.fn.input("Sequence to insert: ")
--     if seq == "" then
--         print("\nAborted")
--         return
--     end
--
--     local escaped = vim.fn.escape(seq, [[/\&~]])
--
--     local start_line = vim.fn.line(".")
--     local end_line = start_line + count - 1
--     local command = string.format("%d,%ds/^/%s/", start_line, end_line, escaped)
--     print("will execute: " .. command)
--     vim.cmd(command)
-- end, { desc = "Prepend sequence to N lines" })

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})

vim.api.nvim_create_user_command("SemanticToggle", function()
    local enabled = vim.b.semantic_tokens_enabled ~= false
    vim.lsp.semantic_tokens.enable(not enabled, { bufnr = 0 })
    vim.b.semantic_tokens_enabled = not enabled
    print("Semantic tokens " .. (not enabled and "ON" or "OFF"))
end, {})

-- Installs lazy nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        error("Error cloning lazy.nvim:\n" .. out)
    end
end

local rtp = vim.opt.rtp
rtp:prepend(lazypath)

local parsers = {
    "bash",
    "c",
    "java",
    "python",
    "rust",
}
local parsers_set = {}
for _, lang in ipairs(parsers) do
    parsers_set[lang] = true
end

vim.filetype.add({
    filename = {
        ["bash_profile"] = "sh",
        [".bash_profile"] = "sh",
    },
})

vim.treesitter.language.register("bash", { "sh" })

vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if lang and parsers_set[lang] then
            vim.treesitter.start(args.buf, lang)
        end
    end,
})

local function centered_float(fn, cfg)
    local width = math.floor((vim.o.columns - 16) / 2)
    local height = vim.o.lines - 8
    local orig = vim.lsp.util.open_floating_preview

    vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
        opts = opts or {}
        opts.border = "rounded"
        opts.max_width = width
        opts.max_height = height
        vim.lsp.util.open_floating_preview = orig
        local bufnr, winid = orig(contents, syntax, opts, ...)
        if winid and vim.api.nvim_win_is_valid(winid) then
            vim.api.nvim_win_set_config(winid, {
                relative = "editor",
                anchor = "NW",
                width = width,
                height = height,
                row = 2,
                col = math.floor(vim.o.columns / 2),
                border = cfg.border,
                title = cfg.title or "",
                title_pos = "center",
            })
        end
        return bufnr, winid
    end

    fn({})
end

vim.keymap.set("n", "<F5>", function()
    require("dap").continue()
end, { desc = "[D]ap continue" })

vim.keymap.set("n", "<F10>", function()
    require("dap").step_over()
end, { desc = "[D]ap step over" })

vim.keymap.set("n", "<F11>", function()
    require("dap").step_into()
end, { desc = "[D]ap step into" })

vim.keymap.set("n", "<F12>", function()
    require("dap").step_out()
end, { desc = "[D]ap step out" })

vim.keymap.set("n", "<leader>db", function()
    require("dap").toggle_breakpoint()
end, { desc = "[D]ap toggle [B]reakpoint" })

vim.keymap.set("n", "<leader>dq", function()
    require("dap").disconnect()
end, { silent = true, desc = "[D]ap disconnect" })

vim.keymap.set("n", "<leader>ds", function()
    require("dapui").toggle({ layout = 2 })
end, { desc = "[D]apui toggle [S]copes and stacks" })

vim.keymap.set("n", "<leader>do", function()
    require("dapui").open({ reset = true })
end, { desc = "[D]apui [O]pen" })

vim.keymap.set("n", "<leader>dc", function()
    require("dapui").close()
end, { desc = "[D]apui [C]lose" })

-- Time a message is visible in the message window.
-- Replaces: msg.msg.timeout
vim.opt.messagesopt:append("timeout:2000")

-- Maximum height while expanded for messages beyond 'cmdheight'.
-- Replaces: msg.cmd.height
vim.opt.messagesopt:append("maxheight:50")

require("vim._core.ui2").enable({
    -- Whether to enable or disable the UI.
    enable = true,
    -- Options related to the message module.
    msg = {
        ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
        ---or table mapping |ui-messages| kinds, triggers and IDs to a target.
        ---Table keys are are matched as a Lua pattern to the message ID. 'default'
        ---mapping applies to any omitted kind: { default = 'cmd', progress = 'msg' }.
        targets = "cmd",
        -- Options related to dialog window.
        dialog = {
            -- Maximum height.
            height = 0.5,
        },
        -- Options related to msg window.
        msg = {
            -- Maximum height.
            height = 0.5,
        },
        -- Options related to message window.
        pager = {
            -- Maximum height.
            height = 0.5,
        },
    },
})

vim.keymap.set("n", "<leader>e", function()
    require("nvim-tree.api").tree.toggle({
        find_file = false,
        update_root = false,
        focus = true,
    })
end, { desc = "[E]xplorer toggle" })

vim.keymap.set("n", "<leader>E", function()
    local api = require("nvim-tree.api")
    local view = require("nvim-tree.view")

    if view.is_visible() then
        -- Tree is open
        local current_win = vim.api.nvim_get_current_win()
        local tree_win = view.get_winnr()

        if current_win == tree_win then
            -- Already focused on tree → toggle it closed
            api.tree.toggle({ find_file = true, update_root = false, focus = true })
        else
            -- Tree open but not focused → focus it and find current file
            api.tree.find_file({ open = true, focus = true, update_root = false })
        end
    else
        -- Tree closed → open it and find file
        api.tree.toggle({ find_file = true, update_root = false, focus = true })
    end
end, { desc = "[E]xplorer toggle (find file)" })

local function snippet_picker()
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local conf = require("telescope.config").values
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local ls = require("luasnip")

    -- get snippets for current filetype + "all" filetype
    local ft = vim.bo.filetype
    local snippets = {}
    for _, snip in ipairs(ls.get_snippets(ft) or {}) do
        table.insert(snippets, snip)
    end
    for _, snip in ipairs(ls.get_snippets("all") or {}) do
        table.insert(snippets, snip)
    end

    if #snippets == 0 then
        vim.notify("No snippets for filetype: " .. ft, vim.log.levels.WARN)
        return
    end

    pickers
        .new({}, {
            prompt_title = "Snippets (" .. ft .. ")",
            finder = finders.new_table({
                results = snippets,
                entry_maker = function(snip)
                    local desc = ""
                    if snip.dscr and snip.dscr[1] then
                        desc = "  —  " .. snip.dscr[1]
                    elseif snip.name then
                        desc = "  —  " .. snip.name
                    end
                    local trigger = snip.trigger or "?"
                    return {
                        value = snip,
                        display = trigger .. desc,
                        ordinal = trigger .. " " .. (snip.name or "") .. " " .. (snip.dscr and snip.dscr[1] or ""),
                    }
                end,
            }),
            sorter = conf.generic_sorter({}),
            attach_mappings = function(prompt_bufnr, _)
                actions.select_default:replace(function()
                    actions.close(prompt_bufnr)
                    local selection = action_state.get_selected_entry()
                    if selection and selection.value then
                        ls.snip_expand(selection.value)
                    end
                end)
                return true
            end,
        })
        :find()
end

local function snippet_picker_with_preview()
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local previewers = require("telescope.previewers")
    local conf = require("telescope.config").values
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local ls = require("luasnip")

    local ft = vim.bo.filetype
    local snippets = {}
    for _, snip in ipairs(ls.get_snippets(ft) or {}) do
        table.insert(snippets, snip)
    end
    for _, snip in ipairs(ls.get_snippets("all") or {}) do
        table.insert(snippets, snip)
    end

    if #snippets == 0 then
        vim.notify("No snippets for filetype: " .. ft, vim.log.levels.WARN)
        return
    end

    pickers
        .new({
            preview = {
                timeout = 500,
                treesitter = true,
            },
            debounce = 100,
        }, {
            prompt_title = "Snippets (" .. ft .. ")",

            finder = finders.new_table({
                results = snippets,
                entry_maker = function(snip)
                    local desc = ""
                    if snip.dscr and snip.dscr[1] then
                        desc = "  —  " .. snip.dscr[1]
                    elseif snip.name then
                        desc = "  —  " .. snip.name
                    end
                    local trigger = snip.trigger or "?"
                    return {
                        value = snip,
                        display = trigger .. desc,
                        ordinal = trigger .. " " .. (snip.name or "") .. " " .. (snip.dscr and snip.dscr[1] or ""),
                    }
                end,
            }),

            sorter = conf.generic_sorter({}),

            previewer = previewers.new_buffer_previewer({
                title = "Snippet Preview",
                define_preview = function(self, entry, status)
                    local snip = entry.value
                    local lines = {}

                    -- header
                    table.insert(lines, "Trigger:     " .. (snip.trigger or "?"))
                    if snip.name then
                        table.insert(lines, "Name:        " .. snip.name)
                    end
                    if snip.dscr and snip.dscr[1] then
                        table.insert(lines, "Description: " .. table.concat(snip.dscr, " "))
                    end
                    table.insert(lines, "")
                    table.insert(lines, "─── Body ───")
                    table.insert(lines, "")

                    -- snippet body
                    local ok, docstring = pcall(function()
                        return snip:get_docstring()
                    end)
                    if ok and docstring then
                        for _, line in ipairs(docstring) do
                            table.insert(lines, line)
                        end
                    else
                        table.insert(lines, "(could not render snippet body)")
                    end

                    vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
                    -- no filetype = no syntax highlighting = cheaper render = less flicker
                    -- if you want syntax highlighting, uncomment:
                    -- vim.bo[self.state.bufnr].filetype = ft

                    vim.schedule(function()
                        local bufnr = self.state.bufnr
                        if not vim.api.nvim_buf_is_valid(bufnr) then
                            return
                        end
                        pcall(vim.treesitter.start, bufnr, ft)
                    end)
                end,
            }),

            attach_mappings = function(prompt_bufnr, _)
                actions.select_default:replace(function()
                    actions.close(prompt_bufnr)
                    local selection = action_state.get_selected_entry()
                    if selection and selection.value then
                        ls.snip_expand(selection.value)
                    end
                end)
                return true
            end,
        })
        :find()
end

vim.keymap.set("n", "<leader>fs", snippet_picker_with_preview, { desc = "[F]ind [S]nippets" })
vim.keymap.set("i", "<C-f>s", snippet_picker_with_preview, { desc = "[F]ind [S]nippets" })

-- keymaps for brackets, paranthesis and quotes
vim.keymap.set("i", "{<CR>", "{<CR>}<C-o>O", { noremap = true })

local function insert_matching(open, close)
    if vim.fn.reg_recording() ~= "" or vim.fn.reg_executing() ~= "" then
        return open
    end

    local line = vim.api.nvim_get_current_line()
    local num_open = 0
    local num_close = 0
    for i = 1, #line do
        local curr = line:sub(i, i)
        if curr == open then
            num_open = num_open + 1
        elseif curr == close then
            num_close = num_close + 1
        end
    end

    if open == close and num_open % 2 == 1 then
        return open
    end

    if num_close > num_open then
        return open
    end
    local col = vim.api.nvim_win_get_cursor(0)[2]
    if line:sub(col, col) == "\\" then
        return open .. "\\" .. close .. "<Left><Left>"
    end
    return open .. close .. "<Left>"
end

vim.keymap.set("i", "[", function()
    return insert_matching("[", "]")
end, { desc = "Inserts matching [] on line", expr = true })

vim.keymap.set("i", "(", function()
    return insert_matching("(", ")")
end, { desc = "Inserts matching () on line", expr = true })

vim.keymap.set("i", '"', function()
    return insert_matching('"', '"')
end, { desc = 'Inserts matching "" on line', expr = true })

vim.keymap.set("i", "`", function()
    return insert_matching("`", "`")
end, { desc = "Inserts matching `` on line", expr = true })

require("lazy").setup({
    -- NOTE: Plugins can be added via a link or github org/name. To run setup automatically, use `opts = {}`

    -- NOTE: Plugins can also be configured to run Lua code when they are loaded.
    --
    -- This is often very useful to both group configuration, as well as handle
    -- lazy loading plugins that don't need to be loaded immediately at startup.
    --
    -- For example, in the following configuration, we use:
    --  event = 'VimEnter'
    --
    -- which loads which-key before all the UI elements are loaded. Events can be
    -- normal autocommands events (`:help autocmd-events`).
    --
    -- Then, because we use the `opts` key (recommended), the configuration runs
    -- after the plugin has been loaded as `require(MODULE).setup(opts)`.

    { -- Fuzzy Finder (files, lsp, etc)
        "nvim-telescope/telescope.nvim",
        -- By default, Telescope is included and acts as your picker for everything.

        enabled = true,
        event = "VimEnter",
        dependencies = {
            "nvim-lua/plenary.nvim",
            { -- If encountering errors, see telescope-fzf-native README for installation instructions
                "nvim-telescope/telescope-fzf-native.nvim",

                -- `build` is used to run some command when the plugin is installed/updated.
                -- This is only run then, not every time Neovim starts up.
                build = "make",

                -- `cond` is a condition used to determine whether this plugin should be
                -- installed and loaded.
                cond = function()
                    return vim.fn.executable("make") == 1
                end,
            },
            { "nvim-telescope/telescope-ui-select.nvim" },
        },
        config = function()
            require("telescope").setup({
                -- You can put your default mappings / updates / etc. in here
                --  All the info you're looking for is in `:help telescope.setup()`
                pickers = {
                    current_buffer_fuzzy_find = { previewer = true, debounce = 1000 },
                    live_grep = { debounce = 500 },
                    buffers = { previewer = true, sort_lastused = true },
                },
                extensions = {
                    ["ui-select"] = {
                        require("telescope.themes").get_dropdown({
                            layout_config = {
                                width = 0.9, -- 90% of screen width
                                height = 0.5,
                            },
                        }),
                    },
                },
            })

            -- Enable Telescope extensions if they are installed
            pcall(require("telescope").load_extension, "fzf")
            pcall(require("telescope").load_extension, "ui-select")
            pcall(require("telescope").load_extension, "telescope_registers")

            local builtin = require("telescope.builtin")
            vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
            vim.keymap.set("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })

            vim.keymap.set("n", "<leader>sf", function()
                builtin.find_files({
                    path_display = { filename_first = { reverse_directories = false } },
                })
            end, { desc = "[S]earch [F]iles" })

            vim.keymap.set("n", "<leader>Sf", function()
                builtin.find_files({
                    cwd = vim.fn.expand("%:p:h"),
                    path_display = { filename_first = { reverse_directories = false } },
                })
            end, { desc = "[S]earch (current dir) [F]iles" })

            vim.keymap.set("n", "<leader>sF", function()
                builtin.find_files({
                    path_display = { filename_first = { reverse_directories = false } },
                    hidden = true,
                    no_ignore = true,
                    no_ignore_parent = true,
                    file_ignore_patterns = {
                        "^%.git/",
                        "/%.git/",
                        "^node_modules/",
                        "/node_modules/",
                        "^target/",
                        "/target/",
                    },
                })
            end, { desc = "[S]earch [F]iles (all)" })

            vim.keymap.set("n", "<leader>SF", function()
                builtin.find_files({
                    cwd = vim.fn.expand("%:p:h"),
                    path_display = { filename_first = { reverse_directories = false } },
                    hidden = true,
                    no_ignore = true,
                    no_ignore_parent = true,
                    file_ignore_patterns = {
                        "^%.git/",
                        "/%.git/",
                        "^node_modules/",
                        "/node_modules/",
                        "^target/",
                        "/target/",
                    },
                })
            end, { desc = "[S]earch (current dir) [F]iles (all)" })

            vim.keymap.set("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
            vim.keymap.set({ "n", "v" }, "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
            --vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })

            vim.keymap.set("n", "<leader>sg", function()
                builtin.live_grep({
                    path_display = { filename_first = { reverse_directories = false } },
                })
            end, { desc = "[S]earch by [G]rep" })

            vim.keymap.set("n", "<leader>Sg", function()
                builtin.live_grep({
                    cwd = vim.fn.expand("%:p:h"),
                    path_display = { filename_first = { reverse_directories = false } },
                })
            end, { desc = "[S]earch by (current dir) [G]rep" })

            vim.keymap.set("n", "<leader>sG", function()
                builtin.live_grep({
                    path_display = { filename_first = { reverse_directories = false } },
                    additional_args = function()
                        return {
                            "--hidden",
                            "--no-ignore",
                            "--glob",
                            "!.git/",
                            "--glob",
                            "!node_modules/",
                            "--glob",
                            "!target/",
                            "--max-count=1",
                        }
                    end,
                })
            end, { desc = "[S]earch by [G]rep (all)" })

            vim.keymap.set("n", "<leader>SG", function()
                builtin.live_grep({
                    cwd = vim.fn.expand("%:p:h"),
                    path_display = { filename_first = { reverse_directories = false } },
                    additional_args = function()
                        return {
                            "--hidden",
                            "--no-ignore",
                            "--glob",
                            "!.git/",
                            "--glob",
                            "!node_modules/",
                            "--glob",
                            "!target/",
                            "--max-count=1",
                        }
                    end,
                })
            end, { desc = "[S]earch by (current dir) [G]rep (all)" })

            vim.keymap.set("n", "<leader><leader>", function()
                builtin.buffers({
                    --path_display = { filename_first = { reverse_directories = false } },
                    path_display = { "filename_first" },
                })
            end, { desc = "[ ] Find existing buffers" })

            vim.keymap.set("n", "<leader>fc", function()
                require("conform").format({
                    async = true,
                    timeout_ms = 10000,
                })
            end, { desc = "[F]ormat [C]ode" })

            -- line_width can be set to "full"
            vim.keymap.set("n", "<leader>sd", function()
                builtin.diagnostics({ line_width = nil })
            end, { desc = "[S]earch [D]iagnostics" })
            vim.keymap.set("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
            vim.keymap.set("n", "<leader>s.", builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
            vim.keymap.set("n", "<leader>sc", builtin.commands, { desc = "[S]earch [C]ommands" })
            vim.keymap.set("n", "<leader>sq", function()
                require("telescope").extensions.telescope_registers.telescope_registers()
            end, { desc = "[S]earch registers" })
            -- vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

            -- :JdtShowLogs

            -- This runs on LSP attach per buffer (see main LSP attach function in 'neovim/nvim-lspconfig' config for more info,
            -- it is better explained there). This allows easily switching between pickers if you prefer using something else!
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("telescope-lsp-attach", { clear = true }),
                callback = function(event)
                    local buf = event.buf

                    vim.keymap.set("n", "grr", function()
                        builtin.lsp_references({
                            path_display = { filename_first = { reverse_directories = false } },
                            show_line = false,
                            jump_type = "never",
                        })
                    end, { buffer = buf, desc = "[G]oto [R]efe[R]ences" })

                    -- Jump to the implementation of the word under your cursor.
                    -- Useful when your language has ways of declaring types without an actual implementation.
                    vim.keymap.set("n", "gri", builtin.lsp_implementations, { buffer = buf, desc = "[G]oto [I]mplementation" })

                    -- Jump to the definition of the word under your cursor.
                    -- This is where a variable was first declared, or where a function is defined, etc.
                    -- To jump back, press <C-t>.
                    vim.keymap.set("n", "grd", builtin.lsp_definitions, { buffer = buf, desc = "[G]oto [D]efinition" })

                    -- Fuzzy find all the symbols in your current document.
                    -- Symbols are things like variables, functions, types, etc.
                    vim.keymap.set("n", "gO", builtin.lsp_document_symbols, { buffer = buf, desc = "Open Document Symbols" })

                    -- Fuzzy find all the symbols in your current workspace.
                    -- Similar to document symbols, except searches over your entire project.
                    vim.keymap.set("n", "gW", builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = "Open Workspace Symbols" })

                    -- Jump to the type of the word under your cursor.
                    -- Useful when you're not sure what type a variable is and you want to see
                    -- the definition of its *type*, not where it was *defined*.
                    vim.keymap.set("n", "grt", builtin.lsp_type_definitions, { buffer = buf, desc = "[G]oto [T]ype Definition" })

                    -- Rename the symbol under your cursor across the workspace.
                    vim.keymap.set("n", "grn", vim.lsp.buf.rename, { buffer = buf, desc = "[R]e[n]ame Symbol" })
                    -- Show code actions available at the cursor (quick fixes, refactors, etc.).
                    vim.keymap.set({ "n", "x" }, "gra", vim.lsp.buf.code_action, { buffer = buf, desc = "[G]oto Code [A]ction" })

                    vim.keymap.set("n", "grh", function()
                        centered_float(vim.lsp.buf.hover, { border = "rounded", title = " LSP Hover " })
                    end, { buffer = buf, desc = "[G]oto [H]hover" })

                    vim.keymap.set("i", "<C-s>", function()
                        vim.lsp.buf.signature_help({
                            border = "rounded",
                            width = 80,
                            max_width = 80,
                            height = 8,
                            max_height = 8,
                        })
                    end, { buffer = buf, desc = "[G]oto [S]ignature help" })
                end,
            })

            -- Override default behavior and theme when searching
            vim.keymap.set("n", "<leader>/", function()
                -- You can pass additional configuration to Telescope to change the theme, layout, etc.
                builtin.current_buffer_fuzzy_find()
                --[[builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
              winblend = 10,
            })
            --]]
            end, { desc = "[/] Fuzzily search in current buffer" })

            -- It's also possible to pass additional configuration options.
            --  See `:help telescope.builtin.live_grep()` for information about particular keys
            vim.keymap.set("n", "<leader>s/", function()
                builtin.live_grep({
                    grep_open_files = true,
                    prompt_title = "Live Grep in Open Files",
                })
            end, { desc = "[S]earch [/] in Open Files" })

            -- Shortcut for searching your Neovim configuration files
            vim.keymap.set("n", "<leader>sn", function()
                builtin.find_files({ cwd = vim.fn.stdpath("config") })
            end, { desc = "[S]earch [N]eovim files" })
        end,
    },
    {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        build = "make install_jsregexp",
        event = "InsertEnter",
        config = function()
            local ls = require("luasnip")

            -- LuaSnip core config
            ls.config.set_config({
                history = true, -- allow jumping back into a snippet you've already left
                updateevents = "TextChanged,TextChangedI", -- live-update dynamic nodes as you type
                enable_autosnippets = true, -- snippets that fire without trigger keypress
                delete_check_events = "TextChanged", -- clean up dead snippets on text change
            })

            -- Path where your snippet files live
            local snippet_path = vim.fn.stdpath("config") .. "/snippets"

            -- Load snippets
            -- 1. Your Lua snippets from ~/.config/nvim/snippets/*.lua
            require("luasnip.loaders.from_lua").lazy_load({
                paths = { snippet_path },
            })
        end,
    },
    {
        -- Autocompletion
        -- See https://cmp.saghen.dev/configuration/general.html
        -- See https://cmp.saghen.dev/configuration/reference.html
        "saghen/blink.cmp",
        event = "VimEnter",
        version = "1.*",
        dependencies = {
            {
                "L3MON4D3/LuaSnip",
            },
        },
        opts = {
            keymap = {
                -- 'default' (recommended) for mappings similar to built-in completions
                --   <c-y> to accept ([y]es) the completion.
                --    This will auto-import if your LSP supports it.
                --    This will expand snippets if the LSP sent a snippet.
                -- 'super-tab' for tab to accept
                -- 'enter' for enter to accept
                -- 'none' for no mappings
                --
                -- For an understanding of why the 'default' preset is recommended,
                -- you will need to read `:help ins-completion`
                --
                -- No, but seriously. Please read `:help ins-completion`, it is really good!
                --
                -- All presets have the following mappings:
                -- <tab>/<s-tab>: move to right/left of your snippet expansion
                -- <c-space>: Open menu or open docs if already open
                -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
                -- <c-e>: Hide menu
                -- <c-k>: Toggle signature help
                --
                -- See :h blink-cmp-config-keymap for defining your own keymap
                preset = "super-tab",
                ["<Tab>"] = { "select_and_accept", "fallback" },
                ["<CR>"] = { "select_and_accept", "fallback" },
                ["<S-Tab>"] = { "fallback" },

                -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
                --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
            },

            appearance = {
                -- mono: for nerd font mono (default)
                -- normal: for nerd font
                nerd_font_variant = "mono",
            },
            completion = {
                -- prefix
                -- full
                keyword = { range = "prefix" },
                menu = {
                    draw = {
                        padding = 1,
                        columns = {
                            { "kind_icon" },
                            { "label", "label_description", gap = 8 },
                        },
                        components = {
                            label = {
                                width = { fill = true },
                            },
                            label_description = {
                                width = { max = 120 },
                            },
                        },
                    },
                    -- border = "rounded",
                    border = nil,
                    winblend = 0,
                    scrollbar = false,
                    min_width = 40,
                    max_height = 15,
                    direction_priority = { "s", "n" },
                },
                documentation = {
                    auto_show = false,
                    auto_show_delay_ms = 500,
                    window = {
                        -- border = "rounded",
                        border = nil,
                        winblend = 0,
                        scrollbar = false,
                        direction_priority = {
                            menu_north = { "n", "s" },
                            menu_south = { "s", "n" },
                        },
                    },
                },
            },
            sources = {
                default = { "lsp", "path", "snippets" },
            },
            snippets = { preset = "luasnip" },
            fuzzy = { implementation = "rust" },
            signature = {
                enabled = true,
                window = {
                    -- border = "rounded",
                    border = nil,
                    winblend = 0,
                    scrollbar = false,
                    min_width = 40,
                    max_height = 15,
                    direction_priority = { "s", "n" },
                },
            },
        },
    },
    {
        "mfussenegger/nvim-jdtls",
        ft = "java", -- lazy-load on java filetype
        dependencies = {
            "mfussenegger/nvim-dap", -- optional, only if you want debugging
        },
    },
    {
        "mfussenegger/nvim-dap-python",
        ft = "python", -- lazy-load on java filetype
        dependencies = {
            "mfussenegger/nvim-dap", -- optional, only if you want debugging
        },
    },
    {
        "rcarriga/nvim-dap-ui",
        dependencies = {
            "mfussenegger/nvim-dap",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            local dap, dapui = require("dap"), require("dapui")

            dap.listeners.on_config["java_internal_console"] = function(config)
                if config.type == "java" then
                    config = vim.deepcopy(config)
                    config.console = "internalConsole"
                end
                return config
            end

            dapui.setup({
                layouts = {
                    -- [1]: primary
                    {
                        elements = {
                            { id = "repl", size = 0.3 },
                            { id = "console", size = 0.7 },
                        },
                        size = 12,
                        position = "bottom",
                    },

                    -- [2]: scopes and stacks
                    {
                        elements = {
                            { id = "scopes", size = 0.7 },
                            { id = "stacks", size = 0.3 },
                            -- { id = 'breakpoints', size = 0.5 },
                            -- { id = 'watches',     size = 0.5 },
                        },
                        size = 0.4,
                        position = "right",
                    },
                },
            })

            dap.listeners.after.event_initialized["dapui_config"] = function()
                dapui.open({ layout = 1 })
                dapui.open({ layout = 2 })
            end

            -- auto open/close UI on debug session
            -- dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end

            -- dap.listeners.before.event_terminated['dapui_config'] = function() dapui.close() end
            -- dap.listeners.before.event_exited['dapui_config'] = function() dapui.close() end
            -- dap.listeners.before.disconnect['dapui_config'] = function() dapui.close() end
            -- Java attach config for debugging running JVMs (e.g., jars started with -agentlib:jdwp=...)
            -- Press F5 to show dialog to attach
            dap.configurations.java = dap.configurations.java or {}
            table.insert(dap.configurations.java, {
                type = "java",
                request = "attach",
                name = "Attach to localhost:5005",
                hostName = "localhost",
                port = 5005,
                projectName = function()
                    local names = {}
                    for _, c in ipairs(require("dap").configurations.java or {}) do
                        if c.projectName and not vim.tbl_contains(names, c.projectName) then
                            table.insert(names, c.projectName)
                        end
                    end
                    if #names == 1 then
                        return names[1]
                    end
                    local co = coroutine.running()
                    vim.ui.select(names, { prompt = "Project:" }, function(choice)
                        coroutine.resume(co, choice)
                    end)
                    return coroutine.yield()
                end,
            })
        end,
    },
    {
        dir = vim.fn.stdpath("config") .. "/lua/lwcsmac",
        lazy = false,
        priority = 1000, -- make sure to load this before all the other start plugins
        config = function()
            require("lwcsmac").setup()
            vim.cmd.colorscheme("lwcsmac")
        end,
    },
    {
        "stevearc/conform.nvim",
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    java = { "intellij" },
                    xml = { "intellij" },
                    html = { "intellij" },
                    c = { "clangformat" },
                    json = { "jq" },
                    lua = { "stylua" },
                    sh = { "shfmt_sh" },
                    bash = { "shfmt_bash" },
                    d2 = { "d2_fmt" },
                    python = { "ruff_format" },
                    rust = { "rustfmt_format" },
                },
                formatters = {
                    intellij = {
                        command = "/usr/share/idea/bin/format.sh",
                        args = {
                            "-s",
                            vim.fn.stdpath("config") .. "/formatters/intellij-codestyle.xml",
                            "$FILENAME",
                        },
                        stdin = false,
                        tmpfile_format = ".conform.$RANDOM.$FILENAME",
                    },
                    clangformat = {
                        command = "clang-format",
                        args = {
                            "--assume-filename",
                            "$FILENAME",
                            "--style=file:" .. vim.fn.stdpath("config") .. "/formatters/.clang-format",
                        },
                    },
                    jq = {
                        command = "jq",
                        args = {
                            "--indent",
                            "2",
                            ".",
                        },
                    },
                    stylua = {
                        command = "stylua",
                        args = {
                            "--config-path",
                            vim.fn.stdpath("config") .. "/formatters/.stylua.toml",
                            "--stdin-filepath",
                            "$FILENAME",
                            "-",
                        },
                    },
                    shfmt_sh = {
                        command = "shfmt",
                        args = { "-i", "4", "-ci", "-ln", "posix", "-" },
                    },
                    shfmt_bash = {
                        command = "shfmt",
                        args = { "-i", "4", "-ci", "-ln", "bash", "-" },
                    },
                    d2_fmt = {
                        command = "d2",
                        args = { "fmt", "$FILENAME" },
                        stdin = false,
                        tmpfile_format = ".conform.$RANDOM.$FILENAME",
                    },
                    -- I1001 = unsorted imports
                    -- F401 = unused imports
                    ruff_organize_imports = {
                        args = {
                            "check",
                            "--fix",
                            "--force-exclude",
                            "--select=I001,F401",
                            "--exit-zero",
                            "--no-cache",
                            "--stdin-filename",
                            "$FILENAME",
                            "-",
                        },
                    },
                    rustfmt_format = {
                        command = "rustfmt",
                        args = { "--emit", "stdout", "--edition", "2024" },
                    },
                },
            })
        end,
    },
    {
        "folke/flash.nvim",
        event = "VeryLazy",
        ---@type Flash.Config
        opts = {
            modes = {
                char = { enabled = false },
                search = { enabled = false },
            },
            labels = "abcdefghijklmnopqrstuvwxyz",
            label = {
                distance = true,
                reuse = "none",
                uppercase = false, -- only use lowercase a-z, no caps
            },
        },
        keys = {
            {
                "s",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump()
                end,
                desc = "Flash",
            },
            {
                "S",
                mode = { "n", "x", "o" },
                function()
                    require("flash").treesitter()
                end,
                desc = "Flash Treesitter",
            },
            {
                "r",
                mode = "o",
                function()
                    require("flash").remote()
                end,
                desc = "Remote Flash",
            },
            {
                "R",
                mode = { "o", "x" },
                function()
                    require("flash").treesitter_search()
                end,
                desc = "Treesitter Search",
            },
        },
    },
    {
        -- See: https://www.nerdfonts.com/cheat-sheet
        -- https://github.com/nvim-tree/nvim-web-devicons
        "nvim-tree/nvim-web-devicons",
        lazy = false,
        config = function()
            require("nvim-web-devicons").setup({
                default = true,
                color_icons = true,
                strict = true,
                override = {
                    default_icon = {
                        -- icon = "\u{ea7b}",
                        icon = "\u{eb60}",
                        name = "Default",
                    },
                },
                -- See below for defaults:
                -- https://github.com/nvim-tree/nvim-web-devicons/blob/master/lua/nvim-web-devicons/default/icons_by_filename.lua
                override_by_filename = {
                    ["pom.xml"] = { icon = "\u{f05c0}", name = "_OF_pom.xml" },
                    ["readme.md"] = { icon = "\u{f0afa}", name = "_OF_readme.md" },
                    ["config"] = { icon = "\u{eb60}", name = "_OF_config" },
                    [".gitignore"] = { icon = "\u{f02a2}", name = "_OF_.gitignore" },
                    ["commit_editmsg"] = { icon = "\u{eb60}", name = "_OF_commit_editmsg" },
                    ["dockerfile"] = { icon = "\u{f0868}", name = "_OF_dockerfile" },
                    [".dockerignore"] = { icon = "\u{f0868}", name = "_OF_.dockerignore" },
                    ["TEMPLATE"] = { icon = "\u{ebc6}", name = "_OF_TEMPLATE" },
                },
                -- See below for defaults:
                -- https://github.com/nvim-tree/nvim-web-devicons/blob/master/lua/nvim-web-devicons/default/icons_by_file_extension.lua
                override_by_extension = {
                    ["java"] = { icon = "\u{ec15}", name = "_OE_java" },
                    ["md"] = { icon = "\u{f0afa}", name = "_OE_md" },
                    ["yml"] = { icon = "\u{e615}", name = "_OE_yml" },
                    ["yaml"] = { icon = "\u{e615}", name = "_OE_yaml" },
                    ["toml"] = { icon = "\u{e615}", name = "_OE_toml" },
                    ["txt"] = { icon = "\u{eb60}", name = "_OE_txt" },
                    ["Dockerfile"] = { icon = "\u{f0868}", name = "_OE_Dockerfile" },
                    ["dockerignore"] = { icon = "\u{f0868}", name = "_OE_dockerignore" },
                    ["service"] = { icon = "\u{ebc6}", name = "_OE_service" },
                    ["timer"] = { icon = "\u{ebc6}", name = "_OE_timer" },
                    ["c"] = { icon = "\u{e61e}", name = "_OE_c" },
                    ["html"] = { icon = "\u{e60e}", name = "_OE_html" },
                    ["bak"] = { icon = "\u{eb60}", name = "_OE_bak" },
                    ["out"] = { icon = "\u{eb60}", name = "_OE_out" },
                    ["json"] = { icon = "\u{e60b}", name = "_OE_json" },
                    ["js"] = { icon = "\u{e60c}", name = "_OE_js" },
                    ["ts"] = { icon = "\u{e628}", name = "_OE_ts" },
                    ["tsx"] = { icon = "\u{e628}", name = "_OE_tsx" },
                    ["css"] = { icon = "\u{e614}", name = "_OE_css" },
                    ["png"] = { icon = "\u{f03e}", name = "_OE_png" },
                    ["jpeg"] = { icon = "\u{f03e}", name = "_OE_jpeg" },
                    ["jpg"] = { icon = "\u{f03e}", name = "_OE_jpg" },
                    ["xml"] = { icon = "\u{f05c0}", name = "_OE_xml" },
                    ["svg"] = { icon = "\u{f05c0}", name = "_OE_svg" },
                    ["lua"] = { icon = "\u{e620}", name = "_OE_lua" },
                    ["scm"] = { icon = "\u{f0627}", name = "_OE_scm" },
                    ["py"] = { icon = "\u{f0320}", name = "_OE_py" },
                    ["TEMPLATE"] = { icon = "\u{ebc6}", name = "_OE_TEMPLATE" },
                },
            })
        end,
    },
    {
        "nvim-tree/nvim-tree.lua",
        version = "*",
        lazy = false,
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            local api = require("nvim-tree.api")

            local function on_attach(bufnr)
                -- load defaults first so you keep all the built-in keybinds
                api.config.mappings.default_on_attach(bufnr)

                vim.keymap.set("n", "<leader><CR>", api.tree.change_root_to_node, { desc = "CD", buffer = bufnr, silent = true })
                vim.keymap.set("n", "<leader>cd", function()
                    local node = api.tree.get_node_under_cursor()
                    local path = node.absolute_path

                    if node.type ~= "file" and node.type ~= "directory" then
                        print("invalid node type " .. node.type .. " at " .. path)
                        return
                    end

                    if node.type == "file" then
                        path = vim.fn.fnamemodify(path, ":h")
                    end

                    print("opening " .. path)

                    -- ghostty +new-window --working-directory=
                    vim.fn.jobstart({ "ghostty", "+new-window", "--working-directory=" .. path }, { detach = true })
                end, { desc = "[C][D] into directory in terminal", buffer = bufnr, silent = true })

                -- then remove "s" so flash can use it
                pcall(vim.keymap.del, "n", "s", { buffer = bufnr })
            end

            api.events.subscribe(api.events.Event.FileCreated, function(data)
                local file_name = data.fname
                vim.schedule(function()
                    vim.cmd.wincmd("p")
                    vim.cmd("noautocmd edit " .. vim.fn.fnameescape(file_name))
                    apply_template_new_file(file_name)
                    vim.cmd("noautocmd write")
                    vim.cmd("filetype detect")
                end)
            end)

            local glyphsGit1 = {
                unstaged = "[u]",
                staged = "[s]",
                unmerged = "[m]",
                renamed = "[r]",
                untracked = "[n]",
                deleted = "[d]",
                ignored = "[i]",
            }
            local glyphsGit2 = {
                unstaged = "",
                staged = "",
                unmerged = "[m]",
                renamed = "[r]",
                untracked = "",
                deleted = "[d]",
                ignored = "",
            }

            require("nvim-tree").setup({
                on_attach = on_attach,
                sort = {
                    sorter = "case_sensitive",
                },
                view = {
                    width = 60,
                },
                git = {
                    enable = true,
                    show_on_dirs = true,
                    show_on_open_dirs = true,
                },
                renderer = {
                    group_empty = true,
                    indent_width = 1,
                    highlight_git = "all",
                    highlight_opened_files = "none",
                    icons = {
                        show = {
                            git = true,
                            folder_arrow = false,
                        },
                        symlink_arrow = " \u{f061} ",
                        glyphs = {
                            symlink = "\u{eb60}",
                            folder = {
                                -- arrow_closed = "\u{f0da}",
                                -- arrow_open   = "\u{f0d7}",
                                arrow_closed = " ",
                                arrow_open = " ",
                                default = "\u{f07b}",
                                open = "\u{f115}",
                                empty = "\u{f07b}",
                                empty_open = "\u{f115}",
                                symlink = "\u{f07b}",
                                symlink_open = "\u{f115}",
                            },
                            git = glyphsGit2,
                        },
                    },
                },
                filters = {
                    dotfiles = false,
                    git_ignored = false,
                },
            })
        end,
    },
    {
        "ThePrimeagen/harpoon",
        branch = "harpoon2",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local harpoon = require("harpoon")

            -- REQUIRED
            harpoon:setup()
            -- REQUIRED

            -- Keymap to add a file to Harpoon
            vim.keymap.set("n", "<leader>ha", function()
                harpoon:list():add()
            end, { desc = "[H]arpoon [A]dd file" })

            vim.keymap.set("n", "<leader>hc", function()
                harpoon:list():clear()
            end, { desc = "[H]arpoon [C]lear files" })

            vim.keymap.set("n", "<leader>hr", function()
                harpoon:list():remove()
            end, { desc = "[H]arpoon [R]remove file" })

            local conf = require("telescope.config").values

            local function toggle_telescope(harpoon_files)
                local file_paths = {}
                local items = harpoon_files.items

                local max_index = 0
                for k, _ in pairs(items) do
                    if type(k) == "number" and k > max_index then
                        max_index = k
                    end
                end

                for i = 1, max_index do
                    local item = items[i]
                    if item ~= nil then
                        table.insert(file_paths, { index = i, path = item.value })
                    end
                end

                require("telescope.pickers")
                    .new({}, {
                        prompt_title = "Harpoon",
                        finder = require("telescope.finders").new_table({
                            results = file_paths,
                            entry_maker = function(entry)
                                return {
                                    value = entry.path,
                                    display = string.format("%d. %s", entry.index, vim.fn.fnamemodify(entry.path, ":t")),
                                    ordinal = vim.fn.fnamemodify(entry.path, ":t"),
                                    path = entry.path,
                                }
                            end,
                        }),
                        previewer = conf.file_previewer({}),
                        sorter = conf.generic_sorter({}),
                    })
                    :find()
            end

            vim.keymap.set("n", "<leader>hf", function()
                toggle_telescope(harpoon:list())
            end, { desc = "Open [H]arpooned [F]iles" })

            -- Select specific files from Harpoon
            vim.keymap.set("n", "<C-1>", function()
                harpoon:list():select(1)
            end, { desc = "Open [H]arpooned file [1]" })

            vim.keymap.set("n", "<C-2>", function()
                harpoon:list():select(2)
            end, { desc = "Open [H]arpooned file [2]" })

            vim.keymap.set("n", "<C-3>", function()
                harpoon:list():select(3)
            end, { desc = "Open [H]arpooned file [3]" })

            vim.keymap.set("n", "<C-4>", function()
                harpoon:list():select(4)
            end, { desc = "Open [H]arpooned file [4]" })

            -- Toggle previous & next buffers stored within Harpoon list
            -- vim.keymap.set("n", "<C-S-P>", function()
            --     harpoon:list():prev()
            -- end)
            -- vim.keymap.set("n", "<C-S-N>", function()
            --     harpoon:list():next()
            -- end)
        end,
    },
    {
        -- See: https://github.com/d2lang/d2-vim
        "d2lang/d2-vim",
        ft = { "d2" },
        -- Ensures they exist without opening a d2 file.
        cmd = { "D2PreviewSelection", "D2ReplaceSelection", "D2PreviewCopy" },
        init = function()
            vim.g.d2_ascii_mode = "extended"
            vim.g.d2_fmt_autosave = 0
        end,
        config = function()
            pcall(vim.keymap.del, "x", "<Leader>d2")
            pcall(vim.keymap.del, "x", "<Leader>rd2")
            pcall(vim.keymap.del, "n", "<Leader>yd2")
        end,
        keys = function()
            local function d2_preview(mode, visual)
                return function()
                    vim.g.d2_ascii_mode = mode
                    if visual then
                        vim.cmd("normal! " .. vim.keycode("<Esc>"))
                        vim.cmd("'<,'>D2PreviewSelection")
                        return
                    end
                    vim.cmd("D2Preview")
                end
            end

            local function d2_substitute(mode)
                return function()
                    vim.g.d2_ascii_mode = mode
                    vim.cmd("normal! " .. vim.keycode("<Esc>"))
                    vim.cmd("'<,'>D2ReplaceSelection")
                end
            end

            local function d2_yank(mode)
                return function()
                    vim.g.d2_ascii_mode = mode
                    vim.cmd("normal! " .. vim.keycode("<Esc>"))
                    vim.cmd("'<,'>D2PreviewCopy")
                end
            end

            return {
                { "<Leader>d2pe", d2_preview("extended", false), mode = "n", ft = "d2", desc = "[D2] [P]review [E]xtended" },
                { "<Leader>d2ps", d2_preview("standard", false), mode = "n", ft = "d2", desc = "[D2] [P]review [S]tandard" },
                { "<Leader>d2pe", d2_preview("extended", true), mode = "x", desc = "[D2] [P]review [E]xtended" },
                { "<Leader>d2ps", d2_preview("standard", true), mode = "x", desc = "[D2] [P]review [S]tandard" },
                { "<Leader>d2se", d2_substitute("extended"), mode = "x", desc = "[D2] [S]ubstitute [E]xtended" },
                { "<Leader>d2ss", d2_substitute("standard"), mode = "x", desc = "[D2] [S]ubstitute [S]tandard" },
                { "<Leader>d2ye", d2_yank("extended"), mode = "n", desc = "[D2] [Y]ank [E]xtended" },
                { "<Leader>d2ys", d2_yank("standard"), mode = "n", desc = "[D2] [Y]ank [S]tandard" },
            }
        end,
    },
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
