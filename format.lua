if nyt.is_actual_readonly() then
	nyt.set_prompt("format: file is readonly")
	return
end

if not nyt.has_selection() then
	nyt.set_prompt("format: an active selection must exist")
	return
end

local handle = io.popen("command -v clang-format", "r")
local exists = handle and handle:read("*a") ~= ""

if handle then
	handle:close()
end

if not exists then
	nyt.set_prompt("format: clang-format does not exist")
	return
end

local sx, sy, ex, ey = nyt.get_selection_limits()

if sx == ex and sy == ey then
	nyt.set_prompt("format: selection must not be empty")
	return
end

local content = nyt.get_selection()
local home = os.getenv("HOME")

function shell_quote(str)
	return "'" .. str:gsub("'", "'\\''") .. "'"
end

local cmd = "bash -c "
	.. shell_quote(
		"clang-format -style=file:"
		.. shell_quote(home .. "/.config/clang-format/.clang-format")
		.. " <(printf '%s' \"$1\")"
	)
	.. " _ "
	.. shell_quote(content)

local handle = io.popen(cmd, "r")

if not handle then
	nyt.set_prompt("format: failed")
	return
end

local output = handle:read("*a")
local success, reason, code = handle:close()

if not success then
	nyt.set_prompt("format: failed (exit: " .. code .. ")")
	return
end

nyt.delete()
nyt.insert(output)