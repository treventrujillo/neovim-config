local ensure_installed = { "lua", "rust", "java", "python", "javascript", "typescript", "tsx" }

require("nvim-treesitter").install(ensure_installed)

vim.api.nvim_create_autocmd("FileType", {
  pattern = ensure_installed,
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    if args.match ~= "yaml" then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
