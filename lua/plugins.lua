return {

  -- Luarocks
  {
    "vhyrro/luarocks.nvim",
    priority = 1000,
    config = function()
      require("luarocks-nvim").setup()
    end,
  },

  -- Alpha (Dashboard)
  {
    "goolord/alpha-nvim",
    lazy = true,
  },

  -- Autopairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = true
  },

  -- Nvim CMP (Autoompletion Engine)
  {
    {
      "hrsh7th/nvim-cmp",
    },
    -- Autocomplete LSP
    {
      "hrsh7th/cmp-nvim-lsp",
      dependencies = {
          "hrsh7th/nvim-cmp"
        },
    },
  },

  -- Colorschemes
  {
    {
      "folke/tokyonight.nvim",
      lazy = false,
    },
    {
      "armannikoyan/rusty",
      lazy = false,
    },
    {
      "rebelot/kanagawa.nvim",
      lazy = false, 
    },
    {
      "bettervim/yugen.nvim",
      lazy = false,
    },
    {
      "slugbyte/lackluster.nvim",
      lazy = false,
    },
  },

  -- Git Signs
  {
    "lewis6991/gitsigns.nvim",
  },

  -- Git Conflict
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    config = true,
  },

  -- Highlight keywords
  {
    "RRethy/vim-illuminate",
    config = function()
      require("illuminate").configure({
        providers = { "lsp", "regex" },
      })
    end,
  },

  -- Show indent characters
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    ---@module "libl"
    ---@type ibl.config
    opts = {},
    config = function()
      require("ibl").setup()
    end
  },

  -- Lualine
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
  },

  -- Luasnip
  {
    "L3MON4D3/LuaSnip",
    version = "v2.4.1",
    run = "make install_jsregexp",
  },

  -- NvimTree
  {
    "nvim-tree/nvim-tree.lua",
    lazy = true,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
  },

  -- Telescope
  {
    'nvim-telescope/telescope.nvim',
    tag = 'v0.1.9',
    dependencies = { 'nvim-lua/plenary.nvim' }
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
  },

  -- Which Key
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      }
    },
  },

  -- Nvim Surround
  {
    "kylechui/nvim-surround",
    config = function()
      require("nvim-surround").setup({})
    end
  },


  -- Mini icons
  {
    "nvim-mini/mini.icons",
    config = function()
      require("mini.icons").setup()
    end
  },

  -- Debugger Adapter Protocol
  {

    {
      "mfussenegger/nvim-dap",
    },

    {
      "rcarriga/nvim-dap-ui",
      dependencies = {
        "mfussenegger/nvim-dap",
        "nvim-neotest/nvim-nio",
      }
    },
  },
}
