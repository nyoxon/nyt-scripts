local command = "ctags"
local handle = io.popen("command -v " .. command)
local exists = handle and handle:read("*a") ~= ""

if handle then
	handle:close()
end

if not exists then
	nyt.set_prompt("symbols: " .. command .. " does not exist")
	
	return
end

function show_cmd(cmd)
	local pipe = io.popen(cmd, "r")
	
	if not pipe then
		nyt.set_prompt("symbols: failed to list languages/kinds")
		return
	end
	
	local output = {}
	
	for line in pipe:lines() do
		table.insert(output, line)
	end
	
	pipe:close()
	
	return output
end

local language = nil
local kinds = nil
local pattern = nil
local recursive = false
local delimiter = ":"

local i = 1

while i <= #arg do
	local value = arg[i]
	
	if value == "--language" or value == "-l" then
		i = i + 1
		language = arg[i]
	
	elseif value == "--kinds" or value == "-k" then
		i = i + 1
		kinds = arg[i]
	
	elseif value == "--pattern" or value == "-p" then
		i = i + 1
		pattern = arg[i]
	
	elseif value == "--recursive" or value == "-r" then
		recursive = true
	
	elseif value == "--delimiter" or value == "-d" then
		i = i + 1
		delimiter = arg[i]
	end
	
	i = i + 1
end

-- local language = arg[1]
-- local kinds = arg[2]
-- local pattern = arg[3]
-- local recursive = arg[4]
-- local delimiter = arg[5] or ":"

function shell_quote(str)
	return "'" .. str:gsub("'", "'\\''") .. "'"
end

if not language then
	local output = show_cmd(command .. " --list-languages")
	
	if not output or #output == 0 then
		nyt.set_prompt("symbols: nothing to show")
		return
	end
	
	local ok = nyt.window(nil, output)
	
	if not ok then
		nyt.set_prompt("symbols: failed")
	end
	
	return
elseif not kinds then
	local output = show_cmd(command .. " --list-kinds=" .. shell_quote(language))
	
	if not output or #output == 0 then
		nyt.set_prompt("symbols: nothing to show")
		return
	end

	local ok = nyt.window(nil, output)
	
	if not ok then
		nyt.set_prompt("symbols: failed")
	end
		
	return
end

local filename = nyt.actual_relative()

if not recursive and not filename then
	nyt.set_prompt("symbols: set must exist on disk")
	return
end

if recursive then
	command = command .. " -R"
end

local cmd = command
	.. " -x"
	.. " --language-force=" .. shell_quote(language)
	.. " --kinds-" .. language .. "=" .. shell_quote(kinds)

if recursive then
	cmd = cmd .. " ."
else
	cmd = cmd .. " " .. shell_quote(filename)
end

local handle = io.popen(cmd, "r")

-- a line of the ctags output is:
-- function_name function line_number file function_signature

if not handle then
	nyt.set_prompt("failed to execute ctags")
	return
end

local entries = {}

for line in handle:lines() do
	local name, kind, line_number, file
		= line:match("^(%S+)%s+(%S+)%s+(%d+)%s+(%S+)")
	
	if name and kind and line_number and file then
		if not pattern or name:match(pattern) then
			table.insert(entries, {
				name = name,
				kind = kind,
				line = line_number,
				file = file
			})
		end
	end
end

handle:close()

if #entries == 0 then
	nyt.set_prompt("symbols: no matching symbols found")
	
	return
end

local groups = {}

for _, entry in ipairs(entries) do
	local file = entry.file
	
	if not groups[file] then
		groups[file] = {}
	end
	
	table.insert(groups[file], entry)
end

for _, group in pairs(groups) do
	table.sort(group, function(a, b)
		return a.line < b.line
	end)
end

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
			nyt.set_prompt("symbols: failed to open " .. file)
			return 1
		end
	end
	
	nyt.set_cursor(1, tonumber(number))
	
	return 1
end)

if ok < 0 then
	nyt.set_prompt("failed")
end