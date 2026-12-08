local map = vim.keymap.set

-- Better up/down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Jump by word with Ctrl+Left/Right, and with Option+Left/Right on macOS,
-- where the system keeps the Ctrl combinations for switching Spaces.
-- Ghostty sends Option+Left/Right as Alt+b / Alt+f, so those are mapped too.
for _, key in ipairs({ "<C-Left>", "<M-Left>", "<M-b>" }) do
    map({ "n", "v", "o" }, key, "b", { silent = true })
end
for _, key in ipairs({ "<C-Right>", "<M-Right>", "<M-f>" }) do
    map({ "n", "v", "o" }, key, "w", { silent = true })
end
-- Insert mode already jumps by word on Ctrl+Left/Right; give Option the same
for _, key in ipairs({ "<M-Left>", "<M-b>" }) do
    map("i", key, "<S-Left>", { silent = true })
end
for _, key in ipairs({ "<M-Right>", "<M-f>" }) do
    map("i", key, "<S-Right>", { silent = true })
end

-- Ctrl+up/down scrolls the buffer while keeping the cursor in place
map("n", "<C-Up>", "<C-y>", { desc = "Scroll Up", silent = true })
map("n", "<C-Down>", "<C-e>", { desc = "Scroll Down", silent = true })

-- Ctrl+Shift+arrows move focus between windows
map("n", "<C-S-Left>", "<C-w>h", { desc = "Focus left window", silent = true })
map("n", "<C-S-Down>", "<C-w>j", { desc = "Focus lower window", silent = true })
map("n", "<C-S-Up>", "<C-w>k", { desc = "Focus upper window", silent = true })
map("n", "<C-S-Right>", "<C-w>l", { desc = "Focus right window", silent = true })

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight", silent = true })

-- Mouse back/forward buttons navigate the jumplist
map("n", "<X1Mouse>", "<C-o>", { desc = "Jump back" })
map("n", "<X2Mouse>", "<C-i>", { desc = "Jump forward" })
-- Cmd+[ / Cmd+] do the same on macOS: the usual Mac back/forward shortcut,
-- and what Logitech's software can send for the mouse side buttons (by
-- default it sends a swipe gesture, which never reaches a terminal).
map("n", "<D-[>", "<C-o>", { desc = "Jump back" })
map("n", "<D-]>", "<C-i>", { desc = "Jump forward" })

-- Resize window using ctrl+meta+arrow keys
map("n", "<C-M-Down>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-M-Up>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-M-Right>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-M-Left>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

if vim.g.neovide then
    local function change_scale(delta)
        local scale = vim.g.neovide_scale_factor or 1
        vim.g.neovide_scale_factor = math.max(0.5, math.min(2, scale + delta))
    end

    map({ "n", "i", "x" }, "<C-=>", function() change_scale(0.1) end, { desc = "Zoom In" })
    map({ "n", "i", "x" }, "<C-+>", function() change_scale(0.1) end, { desc = "Zoom In" })
    map({ "n", "i", "x" }, "<C-->", function() change_scale(-0.1) end, { desc = "Zoom Out" })
    map({ "n", "i", "x" }, "<C-0>", function() vim.g.neovide_scale_factor = 1 end, { desc = "Reset Zoom" })
end

-- Move lines
map("n", "<A-Down>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-Up>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-Down>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-Up>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-Down>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-Up>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- Ctrl+Backspace (Option+Backspace on macOS) to delete word backwards
map("i", "<C-BS>", "<C-w>", { desc = "Delete Word Backwards" })
map("i", "<C-h>", "<C-w>", { desc = "Delete Word Backwards" })
map("i", "<M-BS>", "<C-w>", { desc = "Delete Word Backwards" })

-- Ctrl+Delete to delete word forwards (without copying)
map("i", "<C-Del>", '<C-o>"_de', { desc = "Delete Word Forward" })

-- Ctrl+X (Cmd+X on macOS) to cut current line
for _, key in ipairs({ "<C-x>", "<D-x>" }) do
    map("n", key, "dd", { desc = "Cut current line" })
    map("i", key, "<C-o>dd", { desc = "Cut current line" })
    map("x", key, "d", { desc = "Cut selection" })
end

-- Ctrl+C (Cmd+C on macOS) to copy selection
for _, key in ipairs({ "<C-c>", "<D-c>" }) do
    map("n", key, "yy", { desc = "Copy line" })
    map("i", key, "<C-o>yy", { desc = "Copy line" })
    map("v", key, "y", { desc = "Copy selection" })
end

-- Ctrl+V to paste
-- Paste will place cursor before last character; the l moves it one place to the right to behave as expected
map("i", "<C-v>", "<C-r>+", { desc = "Paste" })
map("n", "<C-v>", "pl", { desc = "Paste" })
map("v", "<C-v>", '"_dP`]l', { desc = "Paste over selected text" }) -- This one is fucking nuts

-- Undo in insert mode
map("i", "<C-z>", "<C-o>u", { desc = "Undo" })

-- Cmd+Z / Cmd+Shift+Z to undo / redo (macOS)
map("n", "<D-z>", "u", { desc = "Undo" })
map("i", "<D-z>", "<C-o>u", { desc = "Undo" })
map("x", "<D-z>", "<esc>u", { desc = "Undo" })
map("n", "<D-S-z>", "<C-r>", { desc = "Redo" })
map("i", "<D-S-z>", "<C-o><C-r>", { desc = "Redo" })
map("x", "<D-S-z>", "<esc><C-r>", { desc = "Redo" })

-- Add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- Ctrl+S to save file; Cmd+S on macOS (<D-…> is the Cmd key, which the
-- terminal has to pass through - Ghostty does for combinations it doesn't use)
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map({ "i", "x", "n", "s" }, "<D-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- Ctrl+Alt+S (Cmd+Option+S on macOS) to save without formatting (see post_setup.lua)
map({ "i", "x", "n", "s" }, "<C-M-s>", "<cmd>WriteNoFormat<cr><esc>", { desc = "Save without formatting" })
map({ "i", "x", "n", "s" }, "<D-M-s>", "<cmd>WriteNoFormat<cr><esc>", { desc = "Save without formatting" })

-- better indenting
map("v", "<S-Tab>", "<gv")
map("v", "<Tab>", ">gv")

-- lazy
map("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- new file
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })

-- quit
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })

-- neo-tree
map("n", "<leader>fe", "<cmd>Neotree toggle<cr>", { desc = "Toggle Neotree" })

local function search_visual_selection()
    local mode = vim.fn.mode()
    local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
    local text = table.concat(lines, "\n")

    if text == "" then
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
        return
    end

    local pattern = "\\V" .. vim.fn.escape(text, "\\"):gsub("\n", "\\n")
    vim.fn.setreg("/", pattern)
    vim.o.hlsearch = true
    vim.api.nvim_feedkeys(vim.keycode("<Esc>n"), "n", false)
end

-- Snacks asks only the language servers attached to the current buffer for
-- workspace symbols, so from any other buffer (the empty one at startup, a
-- Markdown file) it finds nothing. Fall back to every running server.
local function search_symbols_from_any_buffer()
    local lsp = require("snacks.picker.source.lsp")
    if lsp.get_buffer_clients then
        return
    end
    lsp.get_buffer_clients = lsp.get_clients
    lsp.get_clients = function(buf, method)
        local clients = lsp.get_buffer_clients(buf, method)
        if method == "workspace/symbol" and #clients == 0 then
            clients = vim.lsp.get_clients({ method = method })
        end
        return clients
    end
end

-- Ctrl+P (Cmd+P on macOS) quick open: files plus workspace symbols
local function quick_open()
    search_symbols_from_any_buffer()
    Snacks.picker({
        title = "Search files and symbols",
        live = true,
        supports_live = true,
        workspace = true,
        multi = {
            "files",
            "lsp_workspace_symbols",
        },
        filter = {
            transform = function(_, filter)
                filter.pattern = Snacks.picker.util.parse(filter.search)
            end,
        },
        formatters = {
            file = {
                filename_first = true,
                min_width = 50,
            },
        },
        layout = {
            preset = "vscode",
            layout = {
                width = 0.8,
                min_width = 100,
                height = 0.55,
            },
        },
        matcher = {
            cwd_bonus = true,
            frecency = true,
        },
    })
end
map({ "n", "i", "x" }, "<C-p>", quick_open, { desc = "Search files and symbols" })
map({ "n", "i", "x" }, "<D-p>", quick_open, { desc = "Search files and symbols" })
map("n", "<C-f>", "/", { desc = "Search current file" })
map("i", "<C-f>", "<Esc>/", { desc = "Search current file" })
map("x", "<C-f>", search_visual_selection, { desc = "Search selection" })
map({ "n", "i", "x" }, "<C-S-F>", function() Snacks.picker.grep() end, { desc = "Find in files" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find files" })
map("n", "<leader>fs", function() Snacks.picker.grep() end, { desc = "Search in all files" })
map("n", "<leader>fk", function() Snacks.picker.keymaps() end, { desc = "Find keymaps" })

-- Where the repositories live on each machine
local git_root = IS_WINDOWS and "C:/git" or vim.fn.expand("~/Work/git")

local favorite_paths = {
    { name = "Studio",            path = git_root .. "/Studio" },
    { name = "Robot",             path = git_root .. "/Studio/Robot" },
    { name = "Integration Tests", path = git_root .. "/Studio/Robot/IntegrationTests" },
}

map("n", "<leader>fp", function()
    vim.ui.select(favorite_paths, {
        prompt = "Change directory",
        format_item = function(item)
            return item.name .. " - " .. item.path
        end,
    }, function(item)
        if item then
            vim.cmd.cd(vim.fn.fnameescape(item.path))
        end
    end)
end, { desc = "Favorite paths" })

-- buffer commands
-- <leader>bb opens the buffer list (snacks picker); press Ctrl-x or dd to close the highlighted buffer
map("n", "<leader>bb", function() Snacks.picker.buffers() end, { desc = "List buffers" })
-- close the current buffer without disturbing the window layout (snacks)
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete buffer" })

-- show the full diagnostic message for the current line in a floating window
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- project-wide diagnostics list (snacks picker)
map("n", "<leader>cx", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics (project)" })

-- LSP symbol/call pickers
map("n", "<leader>csd", function() Snacks.picker.lsp_symbols() end, { desc = "Document symbols" })
map("n", "<leader>csw", function()
    search_symbols_from_any_buffer()
    Snacks.picker.lsp_workspace_symbols()
end, { desc = "Workspace symbols" })
map("n", "<leader>csi", function() Snacks.picker.lsp_incoming_calls() end, { desc = "Incoming calls" })
map("n", "<leader>cso", function() Snacks.picker.lsp_outgoing_calls() end, { desc = "Outgoing calls" })

-- toggle comment on the current line (normal) or selection (visual)
-- wraps the built-in gcc / gc so it's discoverable under <leader>c
map("n", "<leader>cc", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<leader>cc", "gc", { remap = true, desc = "Toggle comment" })
-- Cmd+/ on macOS, also while typing
map("n", "<D-/>", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<D-/>", "gc", { remap = true, desc = "Toggle comment" })
map("i", "<D-/>", "<cmd>normal gcc<cr>", { desc = "Toggle comment" })

-- jump between uses of the symbol under the cursor (snacks words)
map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev reference" })

-- view noice messages (full command output / errors that scrolled past)
map("n", "<leader>Nd", "<cmd>Noice dismiss<cr>", { desc = "Dismiss messages" })
map("n", "<leader>Nn", "<cmd>Noice pick<cr>", { desc = "Message history" })
map("n", "<leader>Nl", "<cmd>Noice last<cr>", { desc = "Last message" })

-- floating terminal (snacks)
map("n", "<leader>t", function() Snacks.terminal.toggle() end, { desc = "Toggle terminal" })

-- lazygit in a floating popup (snacks)
map("n", "<leader>G", function() Snacks.lazygit() end, { desc = "Open lazy git" })
