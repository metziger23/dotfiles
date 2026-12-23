return 
  {
    "stevearc/oil.nvim",
    version = "*",
    enabled = false,
    -- Optional dependencies
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        view_options = {
          show_hidden = true,
        },
        columns = {
          "icon",
          "permissions",
          "size",
          "mtime",
        },
        win_options = {
          winbar = "%{v:lua.require('oil').get_current_dir()}",
        },
        keymaps = {
          ["g?"] = "actions.show_help",
          ["<CR>"] = "actions.select",
          ["<M-w>v"] = {
            "actions.select",
            opts = { vertical = true },
            desc = "Open the entry in a vertical split",
          },
          ["<M-w>s"] = {
            "actions.select",
            opts = { horizontal = true },
            desc = "Open the entry in a horizontal split",
          },
          ["<M-t>"] = { "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
          ["<M-p>"] = "actions.preview",
          ["<C-c>"] = "actions.close",
          -- ["+"] = "actions.refresh",
          ["-"] = "actions.parent",
          ["_"] = "actions.open_cwd",
          ["`"] = "actions.cd",
          ["~"] = {
            "actions.cd",
            opts = { scope = "tab" },
            desc = ":tcd to the current oil directory",
            mode = "n",
          },
          ["|"] = {
            "actions.cd",
            opts = { scope = "win" },
            desc = ":lcd to the current oil directory",
            mode = "n",
          },
          ["gs"] = "actions.change_sort",
          ["gx"] = "actions.open_external",
          ["g."] = "actions.toggle_hidden",
          ["g\\"] = "actions.toggle_trash",
        },
        -- Set to false to disable all of the above keymaps
        use_default_keymaps = false,
      })
      vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
      vim.keymap.set("n", "_", function()
        require("oil").open(vim.fn.getcwd())
      end, { desc = "Open cwd" })
    end,
  }

