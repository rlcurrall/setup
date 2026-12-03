-- Use Rex defaults, with Vim-style shortcuts for focusing panes.
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })

-- Open a terminal command in a new pane, tab, or session, starting in the focused
-- pane's directory.
local function terminal_launcher(label, title, command)
  return function(ctx)
    local where = rex.ui.pick({
      title = "Open " .. title .. " in",
      items = {
        { id = "pane", title = "Pane", subtitle = "Split right of the focused pane", icon = "terminal" },
        { id = "tab", title = "Tab", subtitle = "New tab in this session", icon = "plus" },
        { id = "session", title = "Session", subtitle = "New session", icon = "folder" },
      },
    })
    if where == nil then
      return
    end

    local cwd = ""
    if ctx.block_id then
      local res = rex.call("block.method", {
        session_id = ctx.session_id,
        block_id = ctx.block_id,
        method = "pwd",
      })
      if res and res.pwd then
        -- pwd is a file:// URL; keep the path and decode it.
        cwd = res.pwd:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(h)
          return string.char(tonumber(h, 16))
        end)
      end
    end

    local layout = {
      block = {
        flavor = "com.superlogical.terminal.shell",
        label = label,
        options = {
          command = command,
          cwd = cwd,
          interactive = true,
        },
      },
    }

    if where == "pane" then
      return rex.call("session.new_split", {
        session_id = ctx.session_id,
        anchor_id = ctx.block_id,
        direction = "horizontal",
        side = "after",
        focus = true,
        layout = layout,
      })
    elseif where == "tab" then
      return rex.call("session.new_window", {
        session_id = ctx.session_id,
        window_label = label,
        layout = layout,
      })
    end

    local directory = cwd:match("([^/]+)/*$") or label
    local res, err = rex.call("session.create", {
      label = label .. " " .. directory,
      initial_windows = { { window_label = label, layout = layout } },
    })
    if res then
      rex.client.queue("session.select", { session_id = res.session_id })
    end
    return res, err
  end
end

rex.action({
  name = "claude_yolo",
  title = "Claude (Skip Permissions)",
  description = "Open claude --dangerously-skip-permissions in the focused pane's directory.",
  keywords = "claude ai agent dangerously skip permissions",
  run = terminal_launcher("claude", "Claude", { "claude", "--dangerously-skip-permissions" }),
})

rex.action({
  name = "codex",
  title = "Codex",
  description = "Open codex in the focused pane's directory.",
  keywords = "codex openai ai agent",
  run = terminal_launcher("codex", "Codex", { "codex" }),
})

rex.action({
  name = "ladybird_terminal",
  title = "Ladybird (Terminal)",
  description = "Open a URL in Ladybird's headless terminal mode.",
  keywords = "ladybird browser web url headless terminal",
  run = function(ctx)
    local url = rex.ui.input({
      title = "Open URL in Ladybird",
      placeholder = "https://example.com",
      confirm = "Open URL",
    })
    if url == nil then
      return
    end
    url = url:match("^%s*(.-)%s*$")
    if url == "" then
      return
    end
    if not url:match("^[%a][%w+.-]*://") then
      url = "https://" .. url
    end

    return terminal_launcher("ladybird", "Ladybird", {
      "/Applications/Ladybird.app/Contents/MacOS/Ladybird",
      "--headless=terminal",
      url,
    })(ctx)
  end,
})
