-- LaTeX estilo Overleaf: código en Neovim + PDF en zathura al lado, con SyncTeX.
-- Basado en el extra lang.tex de LazyVim (vimtex + texlab + treesitter), sin activar el extra.
--
--   <leader>cp  Iniciar/detener compilación continua (abre el PDF al primer compilado)
--   <leader>cv  Saltar en el PDF a la línea actual (forward search)
--   <leader>ce  Ver errores/advertencias de compilación
--   <leader>ct  Índice del documento (secciones, figuras, etc.)
--   \lc         Borrar los archivos generados (build/)
--   Ctrl+clic en zathura  Saltar en Neovim al código de ese punto (inverse search)
--
-- Mientras compila, el archivo se guarda solo tras ~1 s sin escribir (como Overleaf),
-- y latexmk recompila (incluida la bibliografía con biber/bibtex) cada vez que se guarda.
-- Para usar xelatex/lualatex, primera línea del .tex:  % !TEX program = xelatex

local autosave_delay = 1000 -- ms sin cambios antes de guardar mientras compila

-- Tras abrir el visor, devuelve el foco a la ventana de la terminal (Hyprland).
local function keep_focus_in_editor()
  if vim.fn.executable("hyprctl") == 0 then
    return
  end
  local ok, active = pcall(function()
    return vim.json.decode(vim.fn.system({ "hyprctl", "activewindow", "-j" }))
  end)
  if not ok or type(active) ~= "table" or not active.address then
    return
  end
  local address = active.address
  -- La primera vez zathura tarda un poco en aparecer; se reintenta unas veces.
  for _, ms in ipairs({ 300, 700, 1200 }) do
    vim.defer_fn(function()
      -- Hyprland con config en Lua (Omarchy); si falla, sintaxis clásica
      vim.system(
        { "hyprctl", "dispatch", ('hl.dsp.focus({ window = "address:%s" })'):format(address) },
        {},
        function(res)
          if res.code ~= 0 or not (res.stdout or ""):match("ok") then
            vim.system({ "hyprctl", "dispatch", "focuswindow", "address:" .. address })
          end
        end
      )
    end, ms)
  end
end

return {
  -- Treesitter: bibtex sí; latex lo resalta vimtex (igual que el extra de LazyVim)
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.highlight = opts.highlight or {}
      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, { "bibtex", "latex" })
      end
      if type(opts.highlight.disable) == "table" then
        vim.list_extend(opts.highlight.disable, { "latex" })
      else
        opts.highlight.disable = { "latex" }
      end
    end,
  },

  {
    "lervag/vimtex",
    lazy = false, -- cargarlo en diferido rompe el inverse search
    init = function()
      vim.g.vimtex_view_method = "zathura_simple" -- Wayland: no necesita xdotool
      -- Archivos auxiliares (.aux, .log, .bbl, .toc...) en build/; junto al .tex solo quedan
      -- el PDF y .synctex.gz (zathura lo necesita al lado del PDF para Ctrl+clic)
      vim.g.vimtex_compiler_latexmk = { aux_dir = "build" }
      vim.g.vimtex_mappings_disable = { ["n"] = { "K" } } -- K queda para el hover del LSP
      vim.g.vimtex_quickfix_method = vim.fn.executable("pplatex") == 1 and "pplatex" or "latexlog"
      vim.g.vimtex_quickfix_mode = 2 -- abre la lista de errores sin robar el cursor
      vim.g.vimtex_quickfix_open_on_warning = 0 -- advertencias solo con <leader>ce
      vim.g.vimtex_syntax_conceal_disable = 1 -- mostrar el código tal cual (como en markdown)
    end,
    config = function()
      local group = vim.api.nvim_create_augroup("user_latex", { clear = true })

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "tex",
        callback = function(ev)
          vim.opt_local.spell = true
          vim.opt_local.spelllang = "es"
          vim.opt_local.wrap = true
          vim.opt_local.linebreak = true
          vim.opt_local.conceallevel = 0

          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("<leader>cp", "<cmd>VimtexCompile<cr>", "LaTeX Compile/Preview (toggle)")
          map("<leader>cv", "<cmd>VimtexView<cr>", "LaTeX Jump to PDF")
          map("<leader>ce", "<cmd>VimtexErrors<cr>", "LaTeX Errors")
          map("<leader>ct", "<cmd>VimtexTocToggle<cr>", "LaTeX Table of Contents")
        end,
      })

      -- Autoguardado mientras la compilación continua está activa
      local compiling = {}
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VimtexEventCompileStarted",
        callback = function()
          compiling[vim.api.nvim_get_current_buf()] = true
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VimtexEventCompileStopped",
        callback = function()
          compiling[vim.api.nvim_get_current_buf()] = nil
        end,
      })

      local timers = {}
      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
        group = group,
        pattern = { "*.tex", "*.bib", "*.sty", "*.cls" },
        callback = function(ev)
          local any = next(compiling) ~= nil
          if not any then
            return
          end
          local buf = ev.buf
          if timers[buf] then
            timers[buf]:stop()
          else
            timers[buf] = vim.uv.new_timer()
          end
          timers[buf]:start(autosave_delay, 0, vim.schedule_wrap(function()
            if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].modified then
              vim.api.nvim_buf_call(buf, function()
                vim.cmd("silent! update")
              end)
            end
          end))
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VimtexEventView",
        callback = keep_focus_in_editor,
      })
    end,
  },

  -- texlab (LSP): autocompletado de \ref, \cite, paquetes, etc. Instalado con pacman.
  {
    "neovim/nvim-lspconfig",
    optional = true,
    opts = {
      servers = {
        texlab = {
          mason = false,
          keys = {
            { "<Leader>K", "<plug>(vimtex-doc-package)", desc = "Vimtex Docs", silent = true },
          },
        },
      },
    },
  },
}
