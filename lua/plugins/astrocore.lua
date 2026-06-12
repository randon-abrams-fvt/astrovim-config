-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 256, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = { virtual_text = true, virtual_lines = false }, -- diagnostic settings on startup
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- passed to `vim.filetype.add`
    filetypes = {
      -- see `:h vim.filetype.add` for usage
      extension = {
        foo = "fooscript",
      },
      filename = {
        [".foorc"] = "fooscript",
      },
      pattern = {
        [".*/etc/foo/.*"] = "fooscript",
      },
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "yes", -- sets vim.opt.signcolumn to yes
        wrap = false, -- sets vim.opt.wrap
      },
      g = { -- vim.g.<key>
        -- configure global vim variables (vim.g)
        -- NOTE: `mapleader` and `maplocalleader` must be set in the AstroNvim opts or before `lazy.setup`
        -- This can be found in the `lua/lazy_setup.lua` file
      },
    },
    -- Mappings can be configured through AstroCore as well.
    -- NOTE: keycodes follow the casing in the vimdocs. For example, `<Leader>` must be capitalized
    mappings = {
      -- first key is the mode
      n = {
        -- second key is the lefthand side of the map

        -- navigate buffer tabs
        ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["<Tab>"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["<S-Tab>"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },

        -- toggle between source and header file (searches across folders, like `gf`)
        ["<Leader>ss"] = {
          function()
            local file = vim.fn.expand "%:p"
            local dir = vim.fn.expand "%:p:h"
            local tail = vim.fn.expand "%:t:r" -- filename without dir or extension
            local ext = file:match "%.([^.]+)$"
            if tail == "" or not ext then return end
            local source_exts = { "c", "cc", "cpp", "cxx", "c++", "m", "mm" }
            local header_exts = { "h", "hh", "hpp", "hxx", "h++", "inl" }
            local targets = vim.tbl_contains(source_exts, ext) and header_exts or source_exts

            -- find the project root so the recursive search stays bounded and fast
            local root = vim.fs.root(dir, {
              ".git",
              "compile_commands.json",
              ".clangd",
              "Makefile",
              "CMakeLists.txt",
              ".clang-format",
            }) or dir

            -- search locations in priority order; depth-limited recursion (**3)
            -- prevents the synchronous findfile from freezing on huge trees
            local search_paths = {
              dir, -- same directory as current file (fast, most common case)
              root .. "/**3", -- bounded recursion from the project root
            }

            for _, e in ipairs(targets) do
              local name = tail .. "." .. e
              for _, p in ipairs(search_paths) do
                local found = vim.fn.findfile(name, p)
                if found ~= "" then
                  vim.cmd.edit(vim.fn.fnameescape(vim.fn.fnamemodify(found, ":p")))
                  return
                end
              end
            end
            vim.notify("No matching source/header file found", vim.log.levels.WARN)
          end,
          desc = "Switch source/header",
        },

        -- mappings seen under group name "Buffer"
        ["<Leader>bd"] = {
          function()
            require("astroui.status.heirline").buffer_picker(
              function(bufnr) require("astrocore.buffer").close(bufnr) end
            )
          end,
          desc = "Close buffer from tabline",
        },

        -- tables with just a `desc` key will be registered with which-key if it's installed
        -- this is useful for naming menus
        -- ["<Leader>b"] = { desc = "Buffers" },

        -- setting a mapping to false will disable it
        -- ["<C-S>"] = false,
      },
    },
  },
}
