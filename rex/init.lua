-- Rex configuration. Apply changes with `rex config reload`.

-- Resize panes: ctrl+cmd+arrow nudges the focused pane's border, add shift for bigger steps.
for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("ctrl+cmd+" .. direction, "pane.resize", { direction = direction })
  rex.bind("ctrl+cmd+shift+" .. direction, "pane.resize", { direction = direction, amount = 15 })
end
rex.bind("ctrl+cmd+=", "pane.balance")
