-- Native completion (Neovim 0.12+), replaces nvim-cmp.
-- :h ins-autocompletion  :h lsp-completion  :h cmdline-autocompletion

-- Insert mode -----------------------------------------------------------

vim.o.autocomplete = true

-- Sources for the auto-triggered menu, in priority order -- earlier sources
-- get a larger time slice. The LSP source ("o") is prepended per-buffer on
-- LspAttach, in config/lsp.lua. The ^N caps stop one source flooding the menu.
vim.o.complete = ".^10,w^5,b^5,u^5"

-- noselect: nothing is preselected, so <CR> stays a plain newline.
-- popup:    item docs appear only once you actually select something.
vim.o.completeopt = "menu,menuone,noselect,popup,fuzzy"
vim.o.pumheight = 12

-- <Tab>/<S-Tab> walk the menu, <C-y> accepts, <C-e> dismisses.
vim.keymap.set("i", "<Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Next completion item" })

vim.keymap.set("i", "<S-Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Previous completion item" })

-- Ask the server directly, for spots where autocomplete has not fired.
vim.keymap.set("i", "<C-Space>", function()
  vim.lsp.completion.get()
end, { desc = "Trigger LSP completion" })

-- Command line ----------------------------------------------------------

-- Popup suggestions as you type at ":" and "/", not only on <Tab>.
vim.o.wildmode = "noselect:lastused,full"

vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- Keep <Up>/<Down> on command history rather than the popup.
vim.keymap.set("c", "<Up>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>"
end, { expr = true })

vim.keymap.set("c", "<Down>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>"
end, { expr = true })
