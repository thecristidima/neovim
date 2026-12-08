return {
    "GustavEikaas/easy-dotnet.nvim",
    -- Windows: load on demand (`cmd` / `event` below), because I/O is slow
    -- there. macOS / Linux: load at startup, so that Roslyn starts loading the
    -- solution remembered for this folder right away and Ctrl+P / Cmd+P finds
    -- symbols before any C# file is open.
    lazy = IS_WINDOWS,
    cmd = "Dotnet",
    -- Patterns rather than `ft`, deliberately: loading this spawns the dotnet
    -- server and Roslyn (~1.3s), and `ft = "xml"` would trigger that on every
    -- XML and XAML file, not just project files.
    event = {
        {
            event = { "BufReadPre", "BufNewFile" },
            pattern = { "*.cs", "*.csproj", "*.sln", "*.slnx", "*.cshtml", "*.razor" },
        },
    },
    dependencies = {
        "nvim-lua/plenary.nvim",
        "folke/snacks.nvim",
        "mfussenegger/nvim-dap",
    },
    opts = {
        picker = "snacks",
        test_runner = {
            neotest_integration = true,
        },
    },
}
