-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

-- Use zsh for the built-in terminal (`:terminal`, snacks terminal, etc.) when
-- available and not on Windows. The `-l` makes it a login shell so it sources
-- your zsh config (PATH, aliases) — matters inside the dev container.
if vim.fn.has "win32" == 0 and vim.fn.executable "zsh" == 1 then
  vim.o.shell = vim.fn.exepath "zsh"
  vim.o.shellcmdflag = "-l -c"
end
