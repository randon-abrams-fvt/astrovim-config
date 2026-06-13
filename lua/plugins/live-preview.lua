-- Live preview for Markdown, HTML, AsciiDoc and SVG files in the browser.
-- Pure Lua backend (no Node/Python needed); requires PowerShell on Windows.
-- Markdown/AsciiDoc update as you type; HTML updates on save.
-- Usage:
--   :LivePreview start [file]  -- start previewing (current file if omitted)
--   :LivePreview close         -- stop the server
--   :LivePreview pick          -- pick a file to preview
--   <Leader>mp / <Leader>mP    -- start / stop preview (mapped below)

---@type LazySpec
return {
  "brianhuster/live-preview.nvim",
  cmd = { "LivePreview" },
  ft = { "markdown", "html", "asciidoc" },
  config = function()
    require("livepreview.config").set {
      port = 5500,
      browser = "default", -- use the system default browser
      dynamic_root = false,
      sync_scroll = true,
      picker = "snacks.picker", -- AstroNvim bundles snacks
      address = "127.0.0.1",
    }
  end,
  keys = {
    { "<Leader>mp", "<Cmd>LivePreview start<CR>", desc = "Markdown/HTML live preview" },
    { "<Leader>mP", "<Cmd>LivePreview close<CR>", desc = "Stop live preview" },
  },
}
