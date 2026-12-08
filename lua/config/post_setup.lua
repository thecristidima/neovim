vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function(ev)
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
            if client:supports_method("textDocument/formatting", ev.buf) then
                vim.lsp.buf.format({
                    bufnr = ev.buf,
                    id = client.id,
                    formatting_options = {
                        insertFinalNewline = true,
                        trimFinalNewlines = false,
                    },
                })
                return
            end
        end
    end,
})

vim.api.nvim_create_user_command("WriteNoFormat", function()
    vim.cmd("noautocmd write")
end, {})

local function change_directory(path)
    local directory = vim.fn.fnamemodify(vim.fn.expand(path), ":p")
    if vim.fn.isdirectory(directory) == 0 then
        vim.notify("Not a directory: " .. path, vim.log.levels.ERROR, { title = "Cd" })
        return
    end

    vim.cmd.cd(vim.fn.fnameescape(directory))
    vim.notify("cwd: " .. vim.fn.getcwd(), vim.log.levels.INFO, { title = "Cd" })
end

local function join_path(base, child)
    if child == "." then
        return base
    end

    return base:gsub("[/\\]+$", "") .. "/" .. child
end

local function list_directories(root)
    local function is_skipped(path)
        local name = vim.fs.basename(path)

        return name == ".git" or name == ".jj"
    end

    local directories = { "." }

    -- vim.fs.dir yields paths relative to root; returning false from `skip`
    -- stops it descending, but the directory itself is still yielded.
    for name, type in vim.fs.dir(root, {
        depth = math.huge,
        skip = function(directory)
            return not is_skipped(directory)
        end,
    }) do
        if type == "directory" and not is_skipped(name) then
            table.insert(directories, name)
        end
    end

    table.sort(directories, function(left, right)
        return left:lower() < right:lower()
    end)

    return directories
end

vim.api.nvim_create_user_command("Cd", function(opts)
    local path = vim.trim(opts.args or "")
    if path ~= "" then
        change_directory(path)
        return
    end

    local cwd = vim.fn.getcwd()
    vim.ui.select(list_directories(cwd), { prompt = "Change directory" }, function(choice)
        if choice then
            change_directory(join_path(cwd, choice))
        end
    end)
end, {
    nargs = "?",
    complete = "dir",
    desc = "Change directory",
})

-- Show diagnostics as inline text to the right of the line, but not as
-- E/W/I/H letters in the sign column (keeps the gutter clean for git signs).
vim.diagnostic.config({ virtual_text = true, signs = false })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { link = "DiagnosticSignError" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn", { link = "DiagnosticSignWarn" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo", { link = "DiagnosticSignInfo" })
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint", { link = "DiagnosticSignHint" })

-- Go to implementation the Visual Studio way: jump straight there when there
-- is only one, otherwise pop up a list to pick from.
local function goto_implementation()
    Snacks.picker.lsp_implementations()
end

-- Cmd+Click on macOS. A terminal never tells the program that Cmd is down
-- during a click (mouse reports only carry Shift, Option and Ctrl), so ask
-- macOS itself. Only works when Neovim runs on the Mac whose keyboard is in
-- use, i.e. not over SSH. Stays nil anywhere else.
local cmd_key_held
if vim.fn.has("mac") == 1 and jit then
    pcall(function()
        local ffi = require("ffi")
        ffi.cdef("uint64_t CGEventSourceFlagsState(int32_t stateID);")
        local core_graphics = ffi.load("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics")
        local command_mask = 0x100000 -- kCGEventFlagMaskCommand
        cmd_key_held = function()
            local flags = tonumber(core_graphics.CGEventSourceFlagsState(0))
            return require("bit").band(flags, command_mask) ~= 0
        end
    end)
end

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local nmap = function(keys, func, desc)
            if desc then
                desc = "LSP: " .. desc
            end
            vim.keymap.set("n", keys, func, { buffer = ev.buf, desc = desc })
        end

        nmap("<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
        nmap("<leader>ca", function()
            vim.lsp.buf.code_action({ context = { only = { "quickfix", "refactor", "source" } } })
        end, "Code Action")
        nmap("<leader>cf", vim.lsp.buf.format, "Format Code")
        nmap("<leader>cgd", vim.lsp.buf.definition, "Go to Definition")
        nmap("<leader>cgi", goto_implementation, "Go to Implementation")
        nmap("<leader>cgr", vim.lsp.buf.references, "Go to References")
        nmap("<leader>cD", vim.lsp.buf.hover, "Show symbol documentation")
        -- Parameter info, Visual Studio's Ctrl+Shift+Space. Neovim's own default
        -- for this is Ctrl-S in insert mode, which is taken by save. Windows
        -- Terminal needs a sendInput entry for "[32;6u" to deliver it,
        -- the same trick as Ctrl+Space in nvim-cmp.lua.
        -- Cmd+Shift+Space is the macOS version.
        for _, key in ipairs({ "<C-S-Space>", "<D-S-Space>" }) do
            vim.keymap.set({ "i", "n" }, key, vim.lsp.buf.signature_help,
                { buffer = ev.buf, desc = "LSP: Parameter info" })
        end
        nmap("<F12>", vim.lsp.buf.definition, "Go to Definition")
        -- Terminals on macOS/Linux report Shift+F12 as <F24> and Ctrl+F12 as <F36>
        for _, key in ipairs({ "<S-F12>", "<F24>" }) do
            nmap(key, vim.lsp.buf.references, "Find All References")
        end
        -- Cmd+F12 is the macOS version.
        for _, key in ipairs({ "<C-F12>", "<F36>", "<D-F12>" }) do
            nmap(key, goto_implementation, "Go to Implementation")
        end
        -- Ctrl+Click goes to the definition, as in Visual Studio
        nmap("<C-LeftMouse>", function()
            local pos = vim.fn.getmousepos()
            if pos.winid == 0 or pos.line == 0 then
                return
            end

            vim.api.nvim_set_current_win(pos.winid)
            vim.api.nvim_win_set_cursor(pos.winid, { pos.line, pos.column - 1 })
            vim.lsp.buf.definition()
        end, "Go to Definition")
        -- Cmd+Click is the macOS version: the click does what it always does,
        -- and the jump is added when Cmd is down.
        if cmd_key_held then
            vim.keymap.set("n", "<LeftMouse>", function()
                return cmd_key_held() and "<LeftMouse><Cmd>lua vim.lsp.buf.definition()<CR>" or "<LeftMouse>"
            end, { buffer = ev.buf, expr = true, desc = "LSP: Go to Definition (Cmd+Click)" })
        end

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == "easy_dotnet" then
            nmap("<leader>cRt", "<cmd>Dotnet solution select<cr>", "Dotnet: Select Solution")
            nmap("<leader>cRr", "<cmd>Dotnet lsp restart<cr>", "Dotnet: Restart Roslyn")
            nmap("<leader>cRs", function()
                local ok, current_solution = pcall(require, "easy-dotnet.current_solution")
                local solution = ok and current_solution.try_get_selected_solution() or nil

                if solution then
                    vim.notify(vim.fn.fnamemodify(solution, ":."), vim.log.levels.INFO, { title = "Dotnet solution" })
                else
                    vim.notify("No Dotnet solution selected", vim.log.levels.WARN, { title = "Dotnet solution" })
                end
            end, "Dotnet: Show Solution")
            -- --interactive lets the NuGet feed ask for a sign-in code. These run in a
            -- terminal (not the quickfix variant) so that prompt stays visible.
            nmap("<leader>cRb", "<cmd>Dotnet build solution --interactive<cr>", "Dotnet: Build Solution")
            nmap("<leader>cRB", "<cmd>Dotnet build solution --no-incremental --interactive<cr>",
                "Dotnet: Rebuild Solution")
            nmap("<leader>cRc", "<cmd>Dotnet clean<cr>", "Dotnet: Clean")
        end
    end,
})

-- Keep the two "Go to" entries together at the top of the right-click menu.
-- Entries sort by priority (500 by default), then by creation order, so the
-- built-in "Go to definition" is re-created with a lower number to let
-- "Go to implementation" sit right below it.
vim.cmd([[
    silent! aunmenu PopUp.Go\ to\ definition
    anoremenu 500.100 PopUp.Go\ to\ definition <Cmd>lua vim.lsp.buf.definition()<CR>
    anoremenu 500.110 PopUp.Go\ to\ implementation <Cmd>lua Snacks.picker.lsp_implementations()<CR>
    amenu disable PopUp.Go\ to\ implementation
]])

vim.api.nvim_create_autocmd("MenuPopup", {
    group = vim.api.nvim_create_augroup("user.popupmenu", { clear = true }),
    callback = function()
        local implementation_method = "textDocument/implementation"
        local supports_implementation = false

        for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
            if client:supports_method(implementation_method, 0) then
                supports_implementation = true
                break
            end
        end

        if supports_implementation then
            vim.cmd([[anoremenu enable PopUp.Go\ to\ implementation]])
        else
            vim.cmd([[amenu disable PopUp.Go\ to\ implementation]])
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    group = vim.api.nvim_create_augroup("user.quickfix", { clear = true }),
    callback = function(ev)
        vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close quickfix" })
        vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = ev.buf, silent = true, desc = "Close quickfix" })
    end,
})

-- Briefly highlight yanked text so you can see what got copied
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.hl.on_yank()
    end,
})

-- Reload files that changed on disk (e.g. after a git checkout in lazygit).
-- autoread is on by default; the checktime triggers the actual re-read.
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    command = "checktime",
})

-- Command to toggle inline diagnostics
vim.api.nvim_create_user_command("ToggleInlineDiagnostic", function()
    local new_virtual_text = not vim.diagnostic.config().virtual_text
    vim.diagnostic.config({ virtual_text = new_virtual_text })
end, {})

-- Command to open lazygit in a floating popup (same as <leader>G)
vim.api.nvim_create_user_command("LazyGit", function()
    Snacks.lazygit()
end, {})

-- Command to toggle spellchecker
-- This already exists in neovim, just writing it here because I'll forget it
-- :set spell!


-- Another one I keep forgetting
-- After searching, you can clear the highlights with Esc

-- Automatically enable spell checking
-- Hover over a squigly line and press z= to see fix suggestions
vim.opt.spell = true
vim.opt.spelllang = "en_gb"

-- Use system clipboard
-- TODO Should this be in editor.lua?
if IS_WSL then
    vim.g.clipboard = {
        name = "win32yank-wsl",
        copy = {
            ["+"] = "win32yank.exe -i --crlf",
            ["*"] = "win32yank.exe -i --crlf",
        },
        paste = {
            ["+"] = "win32yank.exe -o --lf",
            ["*"] = "win32yank.exe -o --lf",
        },
        cache_enabled = 0,
    }
end

vim.opt.clipboard = "unnamedplus"

-- On Windows use PowerShell Core (pwsh) as the shell, falling back to
-- Windows PowerShell if pwsh isn't installed.
-- Recipe taken from `:help shell-powershell` - the extra shell* options are
-- required so that :terminal, :!cmd, redirection and exit codes work correctly.
if IS_WINDOWS then
    vim.o.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
    vim.o.shellcmdflag =
        [[-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;$PSDefaultParameterValues['Out-File:Encoding']='utf8';Remove-Alias -Force -ErrorAction SilentlyContinue tee;]]
    vim.o.shellredir = [[2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode]]
    vim.o.shellpipe = [[2>&1 | %%{ "$_" } | tee %s; exit $LastExitCode]]
    vim.o.shellquote = ""
    vim.o.shellxquote = ""
end
