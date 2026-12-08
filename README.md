External tools that need to be installed to make everything work:
- `git`
- `pwsh` (Windows-only)
- `rg`
- `fd`
- `tree-sitter` CLI (0.26.1 or later, from a package manager, not npm) and a C compiler -
  used by `nvim-treesitter` to build parsers, e.g. `brew install tree-sitter-cli`
- `lazygit`
- `win32yank`
- `node` / `npm`
- `.NET SDK` / `dotnet`
- `EasyDotnet` - .NET global tool used by `easy-dotnet.nvim`:
  `dotnet tool install -g EasyDotnet`
- `roslyn-language-server` - .NET global tool:
  `dotnet tool install -g roslyn-language-server --prerelease`
