local handle = io.popen("date", "r")

if handle then
	local output = handle:read("*a")
	handle:close()
	
	output = output:gsub("\n$", "")
	
	nyt.set_prompt(tostring(output))
else
	nyt.set_prompt("date: failed")
end