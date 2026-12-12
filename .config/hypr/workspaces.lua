---@module 'hl'

-- Dynamically loads workspace rules written by nwg-displays (~/.config/hypr/workspaces.conf)
-- so nwg-displays changes apply automatically on reload without manual mirroring.

local function trim(s)
    return s:match("^%s*(.-)%s*$")
end

local conf_path = os.getenv("HOME") .. "/.config/hypr/workspaces.conf"
local f = io.open(conf_path, "r")
if not f then
    return
end

for raw_line in f:lines() do
    local line = trim(raw_line)
    if line ~= "" and not line:match("^#") then
        local rhs = line:match("^workspace%s*=%s*(.+)$")
        if rhs then
            local parts = {}
            for part in rhs:gmatch("[^,]+") do
                table.insert(parts, trim(part))
            end

            local ws = parts[1]
            if ws and ws ~= "" then
                local spec = { workspace = tonumber(ws) or ws }
                for i = 2, #parts do
                    local k, v = parts[i]:match("^([^:]+):(.*)$")
                    if k and v then
                        k = trim(k)
                        v = trim(v)
                        if v == "true" then
                            spec[k] = true
                        elseif v == "false" then
                            spec[k] = false
                        else
                            spec[k] = tonumber(v) or v
                        end
                    end
                end
                hl.workspace_rule(spec)
            end
        end
    end
end

f:close()
