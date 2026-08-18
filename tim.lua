local function get_source_code()
    -- Method 1: Try arg[0] (works for standalone scripts)
    local file_path = arg and arg[0]
    
    -- Method 2: Try debug.getinfo
    if not file_path or file_path == "" then
        local info = debug.getinfo(1, "S")
        if info and info.source then
            file_path = info.source:gsub("^@", "")
        end
    end
    
    -- Method 3: Try to read from the file system
    if file_path and file_path ~= "" then
        local file = io.open(file_path, "r")
        if file then
            local content = file:read("*all")
            file:close()
            return content
        end
    end
    
    -- Method 4: Try to capture from debug info line by line
    local lines = {}
    local i = 1
    while true do
        local info = debug.getinfo(i, "S")
        if not info then break end
        if info.source and info.source:find("@", 1, true) then
            -- Try to get current line
            local line = debug.getinfo(i, "l")
            if line and line.currentline then
                table.insert(lines, "Line " .. line.currentline .. ": " .. 
                    (debug.getinfo(i, "n").name or "unknown"))
            end
        end
        i = i + 1
    end
    
    if #lines > 0 then
        return table.concat(lines, "\n")
    end
    
    return nil
end

-- Main execution
local source = get_source_code()
if source then
    print("=== PROGRAM SOURCE CODE ===")
    print(source)
    print("=== END OF PROGRAM ===")
else
    print("Could not retrieve source code.")
    print("Please make sure the script is saved to a file.")
end
