-- Self-copying script that works in various Lua environments
local function get_source_safely()
    local source = nil
    
    -- Method 1: Try using debug.getinfo and debug.getlocal
    if debug and debug.getinfo then
        -- Try to get the source from debug info
        local info = debug.getinfo(1, "S")
        if info and info.source then
            local file_path = info.source:gsub("^@", "")
            
            -- Try to read the file if io is available
            if io and io.open then
                local file = io.open(file_path, "r")
                if file then
                    source = file:read("*all")
                    file:close()
                    return source
                end
            end
        end
    end
    
    -- Method 2: Try to reconstruct from debug locals (works in some interpreters)
    if debug and debug.getlocal then
        local lines = {}
        local i = 1
        while true do
            local name, value = debug.getlocal(1, i)
            if not name then break end
            if name == "source" or name == "src" then
                table.insert(lines, tostring(value))
            end
            i = i + 1
        end
        if #lines > 0 then
            return table.concat(lines, "\n")
        end
    end
    
    -- Method 3: Try reading from stdin (for piped input)
    if io and io.read then
        -- Save current stdin
        local old_stdin = io.input()
        
        -- Try to read all available input
        local input = io.read("*all")
        if input and #input > 0 then
            return input
        end
    end
    
    return nil
end

-- Try to get the source
local source_code = get_source_safely()

if source_code then
    -- Print with a delimiter
    print(string.rep("=", 50))
    print("PROGRAM SOURCE CODE:")
    print(string.rep("=", 50))
    print(source_code)
    print(string.rep("=", 50))
else
    -- If all methods fail, print this message
    print("Unable to retrieve source code in this environment.")
    print("This may be due to restricted access to:")
    print("  - File system (io library)")
    print("  - Debug library")
    print("  - Standard input")
end
