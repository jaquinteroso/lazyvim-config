-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Corrector ortográfico en español para markdown (LazyVim ya activa spell ahí; solo cambiamos el idioma)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_spelllang", { clear = true }),
  pattern = "markdown",
  callback = function()
    vim.opt_local.spelllang = "es"
  end,
})

-- Markdown sin ocultar nada (```, **, rutas de links/imágenes).
-- <leader>uc sigue funcionando para volver a activar conceal.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_conceal", { clear = true }),
  pattern = "markdown",
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Markdown: Ctrl+c rodea con ` y Ctrl+b rodea con * (modo normal y visual).
-- Normal: si el cursor está sobre una palabra, la rodea (hola -> `hola`);
--         si no (espacio, puntuación, línea vacía), inserta solo el carácter.
-- Visual: rodea la selección (en modo bloque, cada línea por separado).
local function md_wrap(char)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0)) -- col 0-based (bytes)
  local line = vim.api.nvim_get_current_line()
  local cur = vim.fn.strcharpart(line:sub(col + 1), 0, 1)

  if cur ~= "" and vim.fn.match(cur, [[\k]]) == 0 then
    -- Límites de la palabra bajo el cursor
    local m = vim.fn.matchstrpos(line, [[\k*\%]] .. (col + 1) .. [[c\k\+]])
    local s, e = m[2], m[3] -- 0-based, e exclusivo
    vim.api.nvim_buf_set_text(0, row - 1, e, row - 1, e, { char })
    vim.api.nvim_buf_set_text(0, row - 1, s, row - 1, s, { char })
    vim.api.nvim_win_set_cursor(0, { row, col + #char })
  else
    -- Insertar el carácter después del que está bajo el cursor (como `a`)
    local pos = cur == "" and col or col + #cur
    vim.api.nvim_buf_set_text(0, row - 1, pos, row - 1, pos, { char })
    vim.api.nvim_win_set_cursor(0, { row, pos })
  end
end

local function md_wrap_visual(char)
  local mode = vim.fn.mode()
  local regions = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  vim.cmd("normal! \27") -- salir del modo visual
  if #regions == 0 then
    return
  end
  -- Cada región: { {buf, lnum, col_inicio, off}, {buf, lnum, col_fin, off} } (cols 1-based, fin = último byte)
  local spans = {}
  if mode == "\22" then
    for _, r in ipairs(regions) do
      if r[1][3] > 0 then
        table.insert(spans, { r[1][2], r[1][3] - 1, r[2][2], r[2][3] })
      end
    end
  else
    local first, last = regions[1], regions[#regions]
    spans = { { first[1][2], math.max(first[1][3] - 1, 0), last[2][2], last[2][3] } }
  end
  -- De abajo hacia arriba para no desplazar las posiciones pendientes
  for i = #spans, 1, -1 do
    local sl, sc, el, ec = unpack(spans[i])
    vim.api.nvim_buf_set_text(0, el - 1, ec, el - 1, ec, { char })
    vim.api.nvim_buf_set_text(0, sl - 1, sc, sl - 1, sc, { char })
  end
  vim.api.nvim_win_set_cursor(0, { spans[1][1], spans[1][2] })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_markdown_wrap_keys", { clear = true }),
  pattern = "markdown",
  callback = function(ev)
    local o = { buffer = ev.buf }
    vim.keymap.set("n", "<C-c>", function() md_wrap("`") end, vim.tbl_extend("force", o, { desc = "Rodear con ` (markdown)" }))
    vim.keymap.set("n", "<C-b>", function() md_wrap("*") end, vim.tbl_extend("force", o, { desc = "Rodear con * (markdown)" }))
    vim.keymap.set("x", "<C-c>", function() md_wrap_visual("`") end, vim.tbl_extend("force", o, { desc = "Rodear selección con ` (markdown)" }))
    vim.keymap.set("x", "<C-b>", function() md_wrap_visual("*") end, vim.tbl_extend("force", o, { desc = "Rodear selección con * (markdown)" }))
  end,
})
