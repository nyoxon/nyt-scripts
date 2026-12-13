local filename = arg[1] or nyt.actual_filename()

if not filename then
	nyt.set_prompt("Usage: source [filename]<.c/.h>")
	return
end

local extension = filename:match("%.([^%.]+)$")
local target_ext

if extension == "h" then
	target_ext = ".c"
elseif extension == "c" then
	target_ext = ".h"
else
	nyt.set_prompt("Usage: source [actual/filename]<.c/.h>")
	return
end

filename = filename:match("([^/]+)$")
target = filename:gsub("%.[^%.]+$", target_ext)

local pipe = io.popen("find . -type f -print0", "r")

if pipe then
	local output = pipe:read("*a")
	pipe:close()
	
	for path in output:gmatch("([^%z]+)%z") do
		local name = path:match("([^/]+)$")
		
		if name == target then
			local ok = nyt.open_file(path, false)
			
			if ok ~= 0 then
				nyt.set_prompt("source: failed to open " .. path)
			end
			
			return
		end
	end
end