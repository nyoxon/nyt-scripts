-- move the cursor to the end of the first longest line in the current file.
-- line and column numbers passed to the API start at 1.

local line_count = nyt.actual_line_count()

local max_line = 1
local max_line_size = nyt.line_size(1)

if line_count == 1 and max_line_size == 0 then
	nyt.set_prompt("Empty file")
	return
end

for y = 2, line_count do
	local size = nyt.line_size(y)
	
	if size > max_line_size then
		max_line = y
		max_line_size = size
	end
end

-- the end position is one column after the final character.
nyt.set_cursor(max_line_size + 1, max_line)
nyt.set_prompt(string.format(
	"Longest line: line %d (%d characters)",
	max_line,
	max_line_size), true)