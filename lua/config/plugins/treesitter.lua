return {
  "nvim-treesitter/nvim-treesitter",
  -- Full rewrite for Neovim 0.12+; the old `master` branch is obsolete and
  -- incompatible with 0.12's query API (predicate/directive handlers now
  -- receive capture ids mapped to *lists* of nodes, which broke the old
  -- `set-lang-from-info-string!` handler -> "attempt to call method 'range'
  -- (a nil value)" on markdown code fences). See nvim-treesitter issue #8618.
  branch = "main",
  lazy = false, -- the new plugin does not support lazy loading
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({})

    -- Enable treesitter highlighting for any filetype that has a parser
    vim.api.nvim_create_autocmd("FileType", {
      desc = "Start treesitter highlighting",
      group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
      pattern = "*",
      callback = function(args)
        -- get_parser() returns nil + message (it does not error) when no
        -- parser exists for the filetype; only start treesitter then.
        if vim.treesitter.get_parser(args.buf) then
          vim.treesitter.start(args.buf)
        end
      end,
    })
  end,
}
