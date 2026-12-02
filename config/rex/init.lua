-- Use Rex defaults, with Vim-style shortcuts for focusing panes.
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })

-- Open Claude Code in a new pane, tab, or session, starting in the focused
-- pane's directory.
rex.action({
  name = "claude_yolo",
  title = "Claude (Skip Permissions)",
  description = "Open claude --dangerously-skip-permissions in the focused pane's directory.",
  keywords = "claude ai agent dangerously skip permissions",
  run = function(ctx)
    local where = rex.ui.pick({
      title = "Open Claude in",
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
        label = "claude",
        options = {
          command = { "claude", "--dangerously-skip-permissions" },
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
        window_label = "claude",
        layout = layout,
      })
    end

    local label = cwd:match("([^/]+)/*$") or "claude"
    local res, err = rex.call("session.create", {
      label = "claude " .. label,
      initial_windows = { { window_label = "claude", layout = layout } },
    })
    if res then
      rex.client.queue("session.select", { session_id = res.session_id })
    end
    return res, err
  end,
})
