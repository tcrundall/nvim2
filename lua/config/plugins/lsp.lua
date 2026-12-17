if vim.env.NVIM_ANDROID == "true" then
  return {}
end

local base_servers = {
  bashls = {
    settings = {
      bashIde = {
        shfmt = {
          caseIndent = true,
        },
      },
    },
  },
  gopls= {},
  lua_ls = {},
  pyright = {},
  zls = {},
}

local vue_language_server_path = vim.fn.expand("$MASON/packages")
  .. "/vue-language-server"
  .. "/node_modules/@vue/language-server"

local flower_servers = {
  clangd = {},
  cmake = {},
  -- csharp_ls is setup in ./csharpls_extended.lua
  gopls = {},
  ts_ls_config = {
    init_options = {
      plugins = {
        {
          name = "@vue/typescript-plugin",
          location = vue_language_server_path,
          languages = { "vue" },
          configNamespace = "typescript",
        },
      },
    },
    filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" },
  },
  rust_analyzer = {
    settings = {
      ["rust-analyzer"] = {
        check = {
          -- command = "clippy",
          command = "clippy",
        },
      },
    },
  },
  cssls = {},
  jsonls = {},
  eslint = {},
  -- jdtls = {},
  --   settings = {
  --     java = {
  --       configuration = {
  --         runtimes = {
  --           {
  --             name = "JavaSE-23",
  --             path = "/usr/local/sdkman/candidates/java/23-tem",
  --           },
  --         },
  --       },
  --     },
  --   },
  -- },
  -- java_language_server = {
  --   cmd = { "/home/crundallt/opt/java-language-server/dist/lang_server_linux.sh" },
  -- },
}

local nix_servers = {
  nil_ls = {},
}

local rpi_servers = {
  gh_actions_ls = {},
}

local mac_servers = {
  ts_ls = {
    settings = {
      javascript = {
        format = {
          indentSize = 2,
        },
      },
      typescript = {
        format = {
          indentSize = 2,
        },
      },
    },
  },
  eslint = {},
}

local servers = {}
if vim.env.NVIM_ANDOROID ~= "true" then
  servers = vim.tbl_extend("force", servers, base_servers)
end
if vim.env.NVIM_FLOWER == "true" or vim.env.NVIM_SAKURA == "true" then
  servers = vim.tbl_extend("force", servers, flower_servers)
end
if vim.env.NVIM_NIX == "true" then
  servers = vim.tbl_extend("force", servers, nix_servers)
end
if vim.env.NVIM_RPI == "true" then
  servers = vim.tbl_extend("force", servers, rpi_servers)
end
if vim.env.NVIM_MAC == "true" then
  servers = vim.tbl_extend("force", servers, mac_servers)
end

return {
  {
    -- TODO: replace deprecated nvim-lspconfig reference with suggestion.
    -- Will no longer work with nvim-lspconfig v3.0
    "neovim/nvim-lspconfig",
    dependencies = {
      { "saghen/blink.cmp" },
      { "Decodetalkers/csharpls-extended-lsp.nvim" },
      { "j-hui/fidget.nvim", opts = {} },
      {
        "williamboman/mason.nvim",
        config = function()
          require("mason").setup()
        end,
      },
    },
    opts = {
      servers = servers,
    },
    config = function(_, opts)
      for server, config in pairs(opts.servers) do
        -- passing config.capabilities to blink.cmp merges with the capabilities in your
        -- `opts[server].capabilities, if you've defined it
        config.capabilities = require("blink.cmp").get_lsp_capabilities(config.capabilities)
        vim.lsp.config(server, config)
        -- TODO: Can also provide a list of servers and enable in one go,
        -- can also enable dynamically, e.g. could write a user function that disables
        -- a certain LSP for a nvim session
        vim.lsp.enable(server)
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client == nil then
            return
          end

          local floating_window_opts = {
            border = "single",
            title_pos = "left",
          }

          vim.api.nvim_create_user_command("Hover", function()
            vim.lsp.buf.hover(floating_window_opts)
          end, {})

          if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = false })
          end

          if
            client:supports_method("textDocument/formatting")
            and client.name ~= "ts_ls"
            and client.name ~= "cssls"
            and client.name ~= "jsonls"
            and client.name ~= "vue_ls"
            and client.name ~= "lua_ls"
          then
            -- Format the current buffer on save
            vim.api.nvim_create_autocmd("BufWritePre", {
              buffer = args.buf,
              callback = function()
                vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
              end,
            })
          end

          if client:supports_method("textDocument/typeDefinition") then
            vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition)
          end

          if client:supports_method("textDocument/hover") then
            vim.keymap.set("n", "K", function()
              vim.lsp.buf.hover(floating_window_opts)
            end, { buffer = args.buf })
          end

          if client:supports_method("textDocument/signatureHelp") then
            vim.keymap.set("i", "<c-s>", function()
              vim.lsp.buf.signature_help(floating_window_opts)
            end, {})
          end

          if client:supports_method("textDocument/codeAction") then
            -- Create a keymap for vim.lsp.buf.code_action
          end
          if client:supports_method("textDocument/rename") then
            -- Create a keymap for vim.lsp.buf.rename()
          end
          if client:supports_method("textDocument/implementation") then
            -- Create a keymap for vim.lsp.buf.implementation
          end
        end,
      })

      -- :help vim.diagnostic.Opts
      vim.diagnostic.config({
        underline = true, -- underline cause of issue
        signs = { severity = { min = vim.diagnostic.severity.HINT } }, -- add symbol in signs column
        float = {
          border = "double",
        },
        update_in_insert = true,
        severity_sort = true,
        jump = {
          float = true,
          severity = { min = vim.diagnostic.severity.HINT },
        },
      })

      local diagnostic_hints_enable = true
      local diagnostic_virtual_type = "text"

      local function update_config()
        local min_severity
        if diagnostic_hints_enable then
          min_severity = vim.diagnostic.severity.HINT
        else
          min_severity = vim.diagnostic.severity.WARN
        end

        local diagnostic_hints_opts = {
          signs = {
            severity = { min = min_severity },
          },
          jump = {
            float = true,
            severity = { min = min_severity },
          },
        }
        if diagnostic_virtual_type == "lines" then
          diagnostic_hints_opts["virtual_lines"] = {
            severity = { min = min_severity },
          }
          diagnostic_hints_opts["virtual_text"] = false
        elseif diagnostic_virtual_type == "text" then
          diagnostic_hints_opts["virtual_text"] = {
            severity = { min = min_severity },
          }
          diagnostic_hints_opts["virtual_lines"] = false
        end

        vim.diagnostic.config(diagnostic_hints_opts)
      end

      update_config()

      vim.api.nvim_create_user_command("ToggleVirtualType", function()
        if diagnostic_virtual_type == "lines" then
          diagnostic_virtual_type = "text"
        else
          diagnostic_virtual_type = "lines"
        end
        update_config()
      end, {})

      vim.api.nvim_create_user_command("ToggleHints", function()
        local diagnostic_hints_opts = {}
        diagnostic_hints_enable = not diagnostic_hints_enable
        update_config()
      end, {})
    end,
  },
}
