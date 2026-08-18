-- Get the current file path
local file_path = arg[0]

-- If arg[0] doesn't work (e.g., in some interpreters), try debug.getinfo
if not file_path or file_path == "" then
    local info = debug.getinfo(1, "S")
    file_path = info.source
    -- Remove '@' prefix if present (from debug.getinfo)
    if file_path:sub(1,1) == "@" then
        file_path = file_path:sub(2)
    end
end

-- Try to open and read the file
local file = io.open(file_path, "r")
if file then
    local content = file:read("*all")
    file:close()
    print(content)
else
    -- Fallback: try to read from stdin if file can't be opened
    print("Could not open file: " .. file_path)
    print("Trying to read from stdin instead...")
    local input = io.read("*all")
    if input and #input > 0 then
        print(input)
    else
        print("No input available.")
    end
end