return {
  {
    "folke/ts-comments.nvim",
    opts = {
      langs = {
        dts = "// %s",
      },
    },
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
  },
  {
    "pwntester/octo.nvim",
    opts = {
      use_local_fs = true,
    },
  },
  { "sindrets/diffview.nvim", opts = {}, cmd = { "DiffviewOpen" } },
  {
    "nvim-mini/mini.align",
    opts = {},
    keys = {
      { "ga", mode = { "n", "v" } },
      { "gA", mode = { "n", "v" } },
    },
  },

  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    config = true,
  },

  {
    "Wansmer/treesj",
    keys = {
      { "J", "<cmd>TSJToggle<cr>", desc = "Join Toggle" },
    },
    opts = { use_default_keymaps = false, max_join_length = 150 },
  },

  { "nvim-mini/mini.test", cond = vim.fn.isdirectory("tests") == 1 },

  { "LuaCATS/busted", lazy = true },
  { "LuaCATS/luassert", lazy = true },

  {
    "folke/lazydev.nvim",
    opts = function(_, opts)
      local v = vim.version()
      opts.debug = true
      opts.runtime = v and v.prerelease and "~/projects/neovim/runtime" or nil
      vim.list_extend(opts.library, {
        -- { path = "wezterm-types", mods = { "wezterm" } },
        { path = "luassert/library", words = { "assert" } },
        { path = "busted/library", words = { "describe" } },
      })
    end,
  },

  { "markdown-preview.nvim", enabled = false },
}
