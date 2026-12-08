return {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPost", "BufNewFile" },
    -- Default config: shows added/changed/deleted markers in the sign column
    -- and feeds the diff counter in lualine. No staging/commit keymaps - use
    -- lazygit (<leader>G) for that.
    opts = {},
    keys = {
        -- Popup with the before/after of the changed block under the cursor
        { "<leader>gp", function() require("gitsigns").preview_hunk() end, desc = "Preview change" },
        -- Popup with who last changed the current line, when, and the commit message
        { "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, desc = "Blame line" },
    },
}
