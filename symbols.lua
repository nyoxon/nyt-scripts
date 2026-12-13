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

function show_cmd(cmd)
	local pipe = io.popen(cmd, "r")
	
	if not pipe then
		nyt.set_prompt("failed to list languages/kinds")
		return
	end
	
	local output = {}
	
	for line in pipe:lines() do
		table.insert(output, line)
	end
	
	pipe:close()
	
	return output
end

local language = arg[1]
local kinds = arg[2]
local pattern = arg[3]

function shell_quote(str)
	return "'" .. str:gsub("'", "'\\''") .. "'"
end

if not language then
	local output = show_cmd(command .. " --list-languages")
	
	if not output or #output == 0 then
		nyt.set_prompt("nothing to show")
		return
	end
	
	local ok = nyt.window(nil, output)
	
	if not ok then
		nyt.set_prompt("failed")
	end
	
	return
elseif not kinds then
	local output = show_cmd(command .. " --list-kinds=" .. shell_quote(language))
	
	if not output or #output == 0 then
		nyt.set_prompt("nothing to show")
		return
	end

	local ok = nyt.window(nil, output)
	
	if not ok then
		nyt.set_prompt("failed")
	end
		
	return
end

local filename = nyt.actual_absolute()


local cmd = command
	.. " -x"
	.. " --language-force=" .. shell_quote(language)
	.. " --kinds-" .. language .. "=" .. shell_quote(kinds)
	.. " " .. shell_quote(filename)

local handle = io.popen(cmd, "r")

-- a line of the ctags output is:
-- function_name function line_number file function_signature

if not handle then
	nyt.set_prompt("failed to execute ctags")
	return
end

local entries = {}

for line in handle:lines() do
	local name, kind, line_number =
		line:match("^(%S+)%s+(%S+)%s+(%d+)")
	
	if name and kind and line_number then
		if not pattern or name:match(pattern) then
			table.insert(entries, {
				name = name,
				kind = kinds,
				line = tonumber(line_number)
			})
		end
	end
end

handle:close()

if #entries == 0 then
	nyt.set_prompt("no matching symbols found")
	
	return
end

table.sort(entries, function(a, b)
	return a.line < b.line
end)

local output = {}

for i, entry in ipairs(entries) do
	output[i] = entry.line .. ":" .. entry.name
		.. " [" .. entry.kind .. "]"
end

local ok = nyt.window("center", output, function(index, line)
	local number_line = tonumber(line:match("^(%d+):"))
	
	if number_line then
		nyt.set_cursor(1, number_line)
	end

	return 1
end)

if ok < 0 then
	nyt.set_prompt("failed")
end