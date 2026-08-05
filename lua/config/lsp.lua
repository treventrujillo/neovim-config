vim.opt.signcolumn = 'yes'

vim.lsp.config["lua_ls"] = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        -- Nvim's own runtime only -- pulling in every plugin here makes
        -- lua_ls noticeably slower for little gain.
        library = {
          vim.env.VIMRUNTIME .. "/lua",
          "${3rd}/luv/library",
        },
        checkThirdParty = false,
      },
    }
  },
}

vim.lsp.config["rust-analyzer"] = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml" },
  settings = {
    ["rust-analyzer"] = {
      hover = {
        actions = {
          references = {
            enable = true
          }
        }
      },
      completion = {
        -- termSearch = {
        --   enable = false
        -- }
      },
    }
  }
}

-- To update Lombok to a different version:
-- 1. Download the desired version from https://projectlombok.org/downloads/
-- 2. Replace ~/.config/nvim/jdtls/lombok.jar with the new version
-- Or use: curl -L -o ~/.config/nvim/jdtls/lombok.jar https://projectlombok.org/downloads/lombok.jar
local jdtls_data_dir = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
vim.lsp.config["jdtls"] = {
  cmd = {
    "jdtls",
    "--jvm-arg=-javaagent:" .. vim.fn.expand("~/.config/nvim/jdtls/lombok.jar"),
    "-data", jdtls_data_dir,
  },
  filetypes = { "java" },
  root_markers = { "gradlew", "mvnw", "build.gradle", "build.gradle.kts", "pom.xml", ".git" },
  init_options = {
    extendedClientCapabilities = {
      classFileContentsSupport = true,
    },
  },
  settings = {
    java = {
      references = {
        includeDecompiledSources = true,
        includeAccessors = true,
      },
      contentProvider = { preferred = "fernflower" },
      import = {
        maven = { enabled = true },
      },
      maven = { downloadSources = true },
      implementationsCodeLens = { enabled = true },
      referencesCodeLens = { enabled = true },
    },
  },
}

-- Handle jdt:// URIs for navigating to decompiled dependency sources
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "jdt://*",
  callback = function(ev)
    local uri = ev.match
    local clients = vim.lsp.get_clients({ name = "jdtls" })
    if #clients == 0 then return end
    local client = clients[1]
    local resp = client:request_sync("java/classFileContents", { uri = uri }, 5000)
    if resp and resp.result then
      local buf = ev.buf
      vim.bo[buf].modifiable = true
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(resp.result, "\n"))
      vim.bo[buf].filetype = "java"
      vim.bo[buf].modifiable = false
      vim.bo[buf].buftype = "nofile"
    end
  end,
})

vim.lsp.config["pylsp"] = {
  cmd = { "pylsp" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg" },
  settings = {
    pylsp = {
      plugins = {
        jedi = {
          environment = vim.env.VIRTUAL_ENV and (vim.env.VIRTUAL_ENV .. "/bin/python") or vim.fn.exepath("python3"),
        },
        pycodestyle = {
          ignore = { "E501" },
        },
      }
    }
  }
}

vim.lsp.config["postgres_lsp"] = {
  cmd = { "postgres-language-server", "lsp-proxy" },
  filetypes = { "sql" },
  root_markers = { "postgres-language-server.jsonc", ".git" },
  workspace_required = false,
}

vim.lsp.config["yamlls"] = {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose" },
  settings = {
    yaml = {
      schemas = {},
      validate = true,
      schemaStore = { enable = true },
    }
  }
}

vim.lsp.config["ts_ls"] = {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
}

-- Feed LSP items into the native completion menu, alongside the buffer/window
-- sources from 'complete'. See config/completion.lua.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client or not client:supports_method("textDocument/completion") then
      return
    end
    -- autotrigger stays off -- 'autocomplete' drives the popup. Enabling this
    -- is what makes <C-y> expand snippets and apply auto-import text edits.
    vim.lsp.completion.enable(true, client.id, ev.buf)
    -- "o" is 'omnifunc', i.e. vim.lsp.omnifunc. First = highest priority.
    vim.bo[ev.buf].complete = "o," .. vim.o.complete
  end,
})

vim.lsp.enable("jdtls")
vim.lsp.enable("lua_ls")
vim.lsp.enable("rust-analyzer")
vim.lsp.enable("pylsp")
vim.lsp.enable("postgres_lsp")
vim.lsp.enable("yamlls")
vim.lsp.enable("ts_ls")

