local wk = require "which-key"

-- Custom formatter function that uses different formatters per LSP client
local function format_buffer()
  local clients = vim.lsp.get_clients({ bufnr = 0 })

  for _, client in ipairs(clients) do
    if client.name == "jdtls" then
      -- Use google-java-format for Java
      vim.cmd("!google-java-format -i %")
      vim.cmd("e!")
      return
    elseif client.name == "rust-analyzer" then
      -- Use rustfmt for Rust (or could use LSP formatting)
      vim.lsp.buf.format({ async = false })
      return
    elseif client.name == "lua_ls" then
      -- Use stylua for Lua if installed, otherwise LSP formatting
      local stylua_available = vim.fn.executable("stylua") == 1
      if stylua_available then
        vim.cmd("!stylua %")
        vim.cmd("e!")
      else
        vim.lsp.buf.format({ async = false })
      end
      return
    end
  end

  -- Fallback to LSP formatting if no specific formatter is configured
  vim.lsp.buf.format({ async = false })
end
wk.add({
  {
    mode = { "n" },

    -- Alpha
    { "<leader>a", "<cmd>Alpha<Cr>", desc = "Open Alpha Dashboard" },

    -- NvimTree
    { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle File Tree" },
    { "<leader>ec", "<cmd>NvimTreeCollapse<cr>", desc = "Collapse File Tree" },

    -- Telescope
    { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find File" },
    { "<leader>ft", "<cmd>Telescope live_grep <cr>", desc = "Find In Files" },

    -- LSP
    -- { "K", "<cmd>lua vim.lsp.buf.hover({ border = 'single' })<cr>", desc = "Display symbol information. KK to jump into window." },
    { "gd", "<cmd>lua vim.lsp.buf.definition()<cr>", desc = "Jump to symbol definition" },
    { "gD", "<cmd>lua vim.lsp.buf.declaration()<cr>", desc = "Jump to symbol declaration" },
    { "gi", "<cmd>lua vim.lsp.buf.implementation({ border = 'single' })<cr>", desc = "List all implementations" },
    { "go", "<cmd>lua vim.lsp.buf.type_definition()<cr>", desc = "Jump to symbol type definition" },
    { "gr", "<cmd>lua vim.lsp.buf.references()<cr>", desc = "List all symbol references" },
    { "gs", "<cmd>lua vim.lsp.buf.signature_help()<cr>", desc = "Display signature types. <C-s> to cycle overloads" },
    { "ca", "<cmd>lua vim.lsp.buf.code_action()<cr>", desc = "Code Actions"},
    { "cf", format_buffer, desc = "Code Format" },
    -- { "cf", "<cmd>lua vim.lsp.buf.format()<cr>", desc = "Code Format" },
    { "cr", "<cmd>lua vim.lsp.buf.rename()<cr>", desc = "Code rename symbol" },

    -- DAP
    {
      { "<F5>", "<cmd>DapContinue<cr>", desc = "DAP Continue" },
      { "<F6>", "<cmd>DapStepInto<cr>", desc = "DAP Step Into" },
      { "<F7>", "<cmd>DapStepOver<cr>", desc = "DAP Step Over" },
      { "<F8>", "<cmd>DapStepOut<cr>", desc = "DAP Step Out" },
      { "<leader>b", "<cmd>DapToggleBreakpoint<cr>", desc = "DAP Toggle Breakpoint" },
      { "<leader>dr", "<cmd>DapToggleRepl<cr>", desc = "DAP Toggle REPL" },
    },
  },

  -- { "<F3>", format_buffer, mode = {"n", "x"}, desc = "Format buffer with LSP-specific formatter" },

  -- Git Conflict
  { "<leader>gc", group = "Git Conflict" },
  { "<leader>gco", "<cmd>GitConflictChooseOurs<cr>", desc = "Choose Ours" },
  { "<leader>gct", "<cmd>GitConflictChooseTheirs<cr>", desc = "Choose Theirs" },
  { "<leader>gcb", "<cmd>GitConflictChooseBoth<cr>", desc = "Choose Both" },
  { "<leader>gcn", "<cmd>GitConflictChooseNone<cr>", desc = "Choose None" },
  { "<leader>gcl", "<cmd>GitConflictListQf<cr>", desc = "List Conflicts (Quickfix)" },
  { "]x", "<cmd>GitConflictNextConflict<cr>", desc = "Next Conflict" },
  { "[x", "<cmd>GitConflictPrevConflict<cr>", desc = "Prev Conflict" },

  -- Git
  { "<leader>gt", group = "Git" },
  { "<leader>gtb", "<cmd>Gitsigns blame<cr>", desc = "Git Blame" },

  { "<leader>q", "<cmd>q<cr>", mode = {"n", "v"}, desc = "Quit" },
  { "<leader>w", "<cmd>w<cr>", mode = {"n", "v"}, desc = "Write" },
})
