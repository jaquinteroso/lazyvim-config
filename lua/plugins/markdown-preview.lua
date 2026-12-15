-- Vista previa de markdown en el navegador (solo lectura), estilo Overleaf.
-- Especificación copiada del extra lang.markdown de LazyVim, sin el resto del extra
-- (sin render-markdown, markdownlint ni formateo).
return {
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = function()
      require("lazy").load({ plugins = { "markdown-preview.nvim" } })
      vim.fn["mkdp#util#install"]()
    end,
    init = function()
      vim.g.mkdp_theme = "dark"
      vim.g.mkdp_combine_preview = 1
      vim.g.mkdp_auto_close = 0
      -- WSL: abre el navegador de Windows con wslview (paquete wslu); Omarchy: su lanzador de webapps
      vim.g.mkdp_browser = vim.fn.has("wsl") == 1 and "wslview" or "omarchy-launch-webapp"
      -- Copia de app/_static/markdown.css con reglas @media print para PDF limpio
      vim.g.mkdp_markdown_css = vim.fn.stdpath("config") .. "/mkdp/markdown.css"
      -- Valores por defecto de plugin/mkdp.vim; solo cambia mkit.breaks (saltos de línea como Obsidian).
      -- El encabezado (nombre del archivo + interruptor claro/oscuro) se oculta solo al imprimir, en mkdp/markdown.css
      vim.g.mkdp_preview_options = {
        mkit = { breaks = true },
        katex = vim.empty_dict(),
        uml = vim.empty_dict(),
        maid = vim.empty_dict(),
        disable_sync_scroll = 0,
        sync_scroll_type = "middle",
        hide_yaml_meta = 1,
        sequence_diagrams = vim.empty_dict(),
        flowchart_diagrams = vim.empty_dict(),
        content_editable = false,
        disable_filename = 0,
        toc = vim.empty_dict(),
      }
    end,
    keys = {
      {
        "<leader>cp",
        ft = "markdown",
        "<cmd>MarkdownPreviewToggle<cr>",
        desc = "Markdown Preview",
      },
    },
    config = function()
      vim.cmd([[do FileType]])
    end,
  },
}
