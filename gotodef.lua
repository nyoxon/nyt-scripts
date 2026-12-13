--[[
	Purpose: create a window showing prototypes and functions that
satisfy a given pattern
]]--


local command = "ctags"
local handle = io.popen("command -v " .. command)
local exists = handle and handle:read("*a") ~= ""

if handle then
	handle:close()
end

if not exists then
	nyt.set_prompt(command .. " does not exist")
	
	return
end

local pattern = nil
local language = "c"
local delimiter = ":"

local i = 1

while i <= #arg do
	local value = arg[i]
	
	if value == "--language" or value == "-l" then
		i = i + 1
		language = arg[i]
	
	elseif value == "--pattern" or value == "-p" then
		i = i + 1
		pattern = arg[i]
	
	elseif value == "--delimiter" or value == "-d" then
		i = i + 1
		delimiter = arg[i]
	end
	
	i = i + 1
end

-- local pattern = arg[1]
-- local language = arg[2] or "c"
-- local delimiter = arg[3] or ":"

if not pattern then
	nyt.set_prompt("Usage: gotodef <pattern>")
	return
end

function shell_quote(str)
	return "'" .. str:gsub("'", "'\\''") .. "'"
end

local cmd = command
	.. " -R"
	.. " -x"
	.. " --language-force=" .. shell_quote(language)
	.. " --kinds-" .. language .. "=fp"
	.. " ."

local pipe = io.popen(cmd, "r")

if not pipe then
	nyt.set_prompt("gotodef: pipe is null")
	
	return
end

local entries = {}

for line in pipe:lines() do
	local name, kind, line_number, file
		= line:match("^(%S+)%s+(%S+)%s+(%d+)%s+(%S+)")
	
	if name and kind and line_number and file then
		if name:match(pattern) then
			table.insert(entries, {
				name = name,
				kind = kind,
				line = line_number,
				file = file
			})
		end
	end
end

pipe:close()

if #entries == 0 then
	nyt.set_prompt("gotodef: not found")
	return
end

table.sort(entries, function(a, b)
	if a.name ~= b.name then
		return a.name < b.name
	end
	
	local priority = {
		["prototype"] = 1,
		["function"] = 2
	}
	
	return priority[a.kind] < priority[b.kind]
end)

local output = {}

for i, entry in ipairs(entries) do
	output[i] = "[" .. string.sub(entry.kind, 1, 1) .. "] "
		.. entry.line
		.. delimiter 
		.. entry.name
		.. delimiter
		.. entry.file
end

local ok = nyt.window("center", output, function(index, line)
	local format = "^%S+%s(%d+)"
		.. delimiter
		.. "[^" .. delimiter .. "]+"
		.. delimiter
		.. "(.+)"
	
	local number, file = line:match(format)
	
	if not number or not file then
		return 1
	end
	
	local actual = nyt.actual_relative()
	
	if not actual or actual ~= file then
		local ok = nyt.open_file(file, false)
		
		if ok < 0 then
			nyt.set_prompt("gotodef: failed to open " .. file)
			return 1
		end
	end
	
	nyt.set_cursor(1, tonumber(number))
	
	return 1
end)

if ok < 0 then
	nyt.set_prompt("gotodef: failed to create window")
end