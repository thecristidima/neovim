-- nvim-treesitter's `main` branch: it only installs parsers and ships queries.
-- Highlighting and indentation are switched on per buffer below. Needs
-- Neovim 0.12+, the `tree-sitter` CLI and a C compiler.
local languages = {
    "c_sharp",
    "json",
    "lua",
    "markdown",
    "markdown_inline",
    "regex",
    "xml",
    "yaml",
}

local function is_large_file(buf)
    local max_filesize = 100 * 1024 -- 100 KiB
    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))

    return ok and stats and stats.size > max_filesize
end

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- this branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
        -- A no-op for parsers that are already installed.
        require("nvim-treesitter").install(languages)

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("user.treesitter", { clear = true }),
            callback = function(ev)
                local lang = vim.treesitter.language.get_lang(ev.match) or ev.match

                if not vim.tbl_contains(languages, lang) or is_large_file(ev.buf) then
                    return
                end

                -- Fails while the parser is still being installed on first launch.
                if not pcall(vim.treesitter.start, ev.buf, lang) then
                    return
                end

                if vim.treesitter.query.get(lang, "indents") then
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
