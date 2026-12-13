local script = "surround"
local open = arg[1]
local close = arg[2]

if not open or not close then
	nyt.set_prompt("Usage: " .. script .. " <open> <close>")
	return
end

function show_error(message)
	nyt.set_prompt(script .. ": " .. message)
end

if not nyt.has_selection() then
	show_error("an active selection must exist")
	return
end

local cx, cy = nyt.cursor()
local sx, sy, ex, ey = nyt.get_selection_limits()

if sx == ex and sy == ey then
	show_error("the active selection must not be empty")
	return
end

nyt.set_cursor(sx, sy)

if nyt.insert(open) ~= 0 then
	show_error("failed to insert open delimiter")
	
	return
end

if sy == ey then
	ex = ex + 1
end

nyt.set_cursor(ex, ey)

if nyt.insert(close) ~= 0 then
	if nyt.undo() ~= 0 then
		sx = sx + 1
		
		if cy == sy then
			cx = cx + 1
		end
		
		show_error("failed to insert close delimiter. undo failed")
	else
		show_error("failed to insert close delimiter, undo was called")
	end
	
	return
end

nyt.select_range(sx, sy, ex + 1, ey)