-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Escapar del modo inserción con jj y jk
vim.keymap.set("i", "jj", "<Esc>", { desc = "Escapar al modo normal" })
vim.keymap.set("i", "jk", "<Esc>", { desc = "Escapar al modo normal" })

-- Alternar idioma del corrector (español/inglés) en el buffer actual
vim.keymap.set("n", "<leader>uk", function()
  local lang = vim.bo.spelllang:match("^es") and "en" or "es"
  vim.opt_local.spelllang = lang
  local msg = "Idioma del corrector: " .. (lang == "es" and "español (es)" or "inglés (en)")
  if not vim.wo.spell then
    msg = msg .. " — corrector apagado (actívalo con <leader>us)"
  end
  vim.notify(msg, vim.log.levels.INFO, { title = "Spell" })
end, { desc = "Toggle Spell Language (es/en)" })

-- Abrir Claude en modo tutor (script ~/.local/bin/tutor) en un panel a la derecha
vim.keymap.set("n", "<leader>at", function()
  Snacks.terminal("tutor", { cwd = LazyVim.root(), win = { position = "right", width = 0.4 } })
end, { desc = "Claude Tutor" })
