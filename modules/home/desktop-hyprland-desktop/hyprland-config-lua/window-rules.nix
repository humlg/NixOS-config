{ cfg, lib, ... }:
let
  # Lua long-bracket string ([[...]]), not a quoted string — class is a regex
  # that may contain backslash escapes Lua would otherwise try to interpret.
  silentAppRules = lib.concatMapStrings (a: ''
    hl.window_rule({
      match            = { ${if a.matchInitial then "initial_class" else "class"} = [[${a.class}]] },
      workspace        = "special:${a.workspace} silent",
      no_initial_focus = true,
      focus_on_activate = false,  -- per-window override of the global; docs/architecture.md
    })
  '') cfg.silentApps;
in
''
  -- ── Window rules ────────────────────────────────────────────────
${silentAppRules}
  hl.window_rule({
    match  = { title = "File Operation Progress" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { initial_title = "^Write:.*" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { initial_title = "Calendar Reminders" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { title = "^Extension:.*" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { initial_class = "org.gnome.Calculator" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { initial_class = "Todoist" },
    float  = true,
    center = true,
  })
  hl.window_rule({
    match  = { initial_class = "mpv" },
    float  = true,
    center = true,
    size   = "1155 650",
  })
  hl.window_rule({
    match  = { class = "^waypaper$" },
    float  = true,
    center = true,
    size   = "800 600",
  })
  hl.window_rule({
    match  = { initial_title = "^Steam$" },
    center = true,
  })
  -- Scrolling: open full-width so new windows add a column instead of halving these.
  hl.window_rule({
    match           = { initial_class = "^(zen|org\\.darktable\\.darktable)$" },
    scrolling_width = 1.0,
  })
''
