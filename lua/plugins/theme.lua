return {
  {
    "omacom/aether.nvim",
    branch = "v3",
    name = "aether",
    priority = 1000,
    opts = {
      colors = {
        bg = "#130f17",
        dark_bg = "#0d0a10",
        darker_bg = "#08070a",
        lighter_bg = "#251a29",

        fg = "#f4eadc",
        dark_fg = "#b3a5b7",
        light_fg = "#d9cddd",
        bright_fg = "#fff7ea",
        muted = "#806b82",

        red = "#ee5f6d",
        yellow = "#f2c66d",
        orange = "#f0915f",
        green = "#75c79a",
        cyan = "#62cfc8",
        blue = "#7b9ee8",
        magenta = "#c778d8",
        brown = "#9a6f58",

        bright_red = "#ff7a84",
        bright_yellow = "#ffda8a",
        bright_green = "#91ddb0",
        bright_cyan = "#82e4dc",
        bright_blue = "#9ab7ff",
        bright_magenta = "#e09aec",

        accent = "#ff5c9a",
        cursor = "#fff7ea",
        foreground = "#f4eadc",
        background = "#130f17",
        selection = "#453045",
        selection_foreground = "#fff7ea",
        selection_background = "#453045",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "aether",
    },
  },
}
