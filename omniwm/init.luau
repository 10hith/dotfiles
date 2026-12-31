-- Hyper+N: focus the next window of the same app (any workspace/monitor), wraps, skips minimized.
local wm = omniwm
wm.keymap.set("Control+Option+Shift+Command+N", function(ctx: ConfigContext)
    local windows, current, app = ctx.windows, ctx.windowId, ctx.bundleId
    if not windows or not current or not app then return end
    if ctx.truncated and ctx.truncated.windows then return end
    local ring: { string } = {}
    local position = 0
    for _, window in windows do
        if window.bundleId == app and (not window.minimized or window.id == current) then
            table.insert(ring, window.id)
            if window.id == current then position = #ring end
        end
    end
    if #ring < 2 or position == 0 then return end
    wm.dispatch("window", "focus", ring[position % #ring + 1])
end, { reads = { "windows" }, label = "Next window of this app" })

-- Hyper+Space: send the focused window to the next display (left to right, then top first; wraps).
wm.keymap.set("Control+Option+Shift+Command+Space", function(ctx: ConfigContext)
    local monitors, placement, id = ctx.monitors, ctx.placement, ctx.windowId
    if not monitors or not placement or not id then return end
    for index, monitor in monitors do
        if monitor.id == placement.display then
            local target = monitors[index % #monitors + 1]
            wm.dispatch("window", "move-to-workspace", id, { display = target.id })
            return
        end
    end
end, { reads = { "placement", "monitors" }, label = "Window to next display" })
