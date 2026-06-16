-- OpenCode AI integration — a Copilot Chat-like experience inside Neovim.
-- Requires the `opencode` CLI to be installed and authenticated:
--   https://opencode.ai/  (e.g. `npm i -g opencode-ai` or `brew install sst/tap/opencode`)
-- After installing, run `opencode auth login` once in a terminal, then `:checkhealth opencode`.

---@type LazySpec
return {
  "NickvanDyke/opencode.nvim",
  -- AstroNvim already provides snacks.nvim; opencode uses it for the chat
  -- terminal, input box, and picker (the nicest, most Copilot-like UI).
  dependencies = { "folke/snacks.nvim" },
  config = function()
    -- Ensure the opencode CLI is reachable even when Neovim is launched in a way
    -- that doesn't source the shell rc (e.g. `docker exec ... nvim` in a dev
    -- container, where opencode lives in ~/.opencode/bin but PATH isn't set up).
    -- Harmless on systems without that directory (e.g. native Windows).
    local opencode_bin = vim.fn.expand "~/.opencode/bin"
    if vim.fn.isdirectory(opencode_bin) == 1 and not (vim.env.PATH or ""):find(opencode_bin, 1, true) then
      vim.env.PATH = opencode_bin .. (package.config:sub(1, 1) == "\\" and ";" or ":") .. vim.env.PATH
    end

    ---@type opencode.Opts
    vim.g.opencode_opts = {
      -- defaults are sensible; add overrides here if desired
    }
    -- required so buffers reload when OpenCode edits files on disk
    vim.o.autoread = true
  end,
  keys = {
    -- ask about the current line / selection (inline-chat style)
    { "<Leader>oa", function() require("opencode").ask "@this: " end, mode = { "n", "x" }, desc = "Ask OpenCode about this" },
    -- ask a free-form question (opens the input prompt)
    { "<Leader>oo", function() require("opencode").ask() end, mode = { "n", "x" }, desc = "Ask OpenCode" },
    -- pick from prompts / commands / sessions (explain, fix, review, test, ...)
    { "<Leader>os", function() require("opencode").select() end, mode = { "n", "x" }, desc = "Select OpenCode action" },
    -- start a new chat session
    { "<Leader>on", function() require("opencode").command "session.new" end, desc = "New OpenCode session" },
    -- send a range to OpenCode (operator, supports dot-repeat)
    { "go", function() return require("opencode").operator "@this " end, mode = { "n", "x" }, expr = true, desc = "Send range to OpenCode" },
    { "goo", function() return require("opencode").operator "@this " .. "_" end, expr = true, desc = "Send line to OpenCode" },
    -- scroll the chat output
    { "<S-C-u>", function() require("opencode").command "session.half.page.up" end, desc = "OpenCode scroll up" },
    { "<S-C-d>", function() require("opencode").command "session.half.page.down" end, desc = "OpenCode scroll down" },
  },
}
