local vars = require("configs.variables")

local M = {}

---@param offset number
---@return nil
function M.zoom(offset)
	local MAX_ZOOM = 3
	local MIN_ZOOM = 1
	local ZOOM_TOGGLE_FACTOR = 1.25

	local current = hl.get_config("cursor.zoom_factor")
	if offset ~= nil then
		current = current + offset
	elseif current ~= MIN_ZOOM then
		current = MIN_ZOOM
	else
		current = ZOOM_TOGGLE_FACTOR
	end
	current = math.max(MIN_ZOOM, math.min(MAX_ZOOM, current))
	hl.config({ cursor = { zoom_factor = current } })
end

function M.scratchpad_cmd(opts)
	return string.format(
		'%s identifier="%s" scratch="%s" exec="%s"',
		vars.SCRATCHPAD,
		opts.identifier,
		opts.scratch,
		opts.exec
	)
end

local waybar_visible = true
local BASE_GAP = 5
local BAR_TOP_GAP = 48

local function apply_waybar_gap()
	hl.config({
		general = {
			gaps_out = waybar_visible and { top = BAR_TOP_GAP, right = BASE_GAP, bottom = BASE_GAP, left = BASE_GAP }
				or BASE_GAP,
		},
	})
end

---Toggle Waybar visibility and adjust top gaps_out so tiled windows stay below the bar when visible.
function M.toggle_waybar()
	waybar_visible = not waybar_visible
	hl.exec_cmd("killall -SIGUSR1 waybar")
	apply_waybar_gap()
end

---Reload Waybar and restore the top gap for the visible bar.
function M.reload_waybar()
	waybar_visible = true
	hl.exec_cmd(vars.RELOAD_WAYBAR)
	apply_waybar_gap()
end

---Toggle maximized state only when the active workspace has multiple windows (or to exit existing fullscreen).
function M.toggle_maximize()
	local win = hl.get_active_window()
	if not win then
		return
	end

	local is_fullscreen = win.fullscreen ~= nil and win.fullscreen ~= 0
	if is_fullscreen then
		hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
		return
	end

	local ws = win.workspace
	if not ws then
		return
	end

	if #hl.get_workspace_windows(ws) > 1 then
		hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
	end
end

return M
