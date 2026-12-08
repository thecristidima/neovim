return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
        },
        ft = { "lua", "json", "jsonc", "xml", "yaml" },
        config = function()
            require("mason").setup()
            require("mason-lspconfig").setup({
                ensure_installed = { "lua_ls", "jsonls", "lemminx", "yamlls" },
            })
        end,
    },
}
