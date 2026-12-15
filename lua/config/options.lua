-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- Portapapeles tmux/OSC52 de Omarchy. En WSL no se carga: Neovim detecta win32yank.exe solo.
if vim.fn.has("wsl") == 0 then
  require('config.remote_clipboard').setup()
end
vim.opt.relativenumber = false
vim.g.autoformat = false
