---@module 'hl'

-- Dynamically loads monitor rules written by nwg-displays (~/.config/hypr/monitors.conf)
-- so nwg-displays changes apply automatically on reload without manual mirroring.

local function trim(s)
    return s:match("^%s*(.-)%s*$")
end

local conf_path = os.getenv("HOME") .. "/.config/hypr/monitors.conf"
local f = io.open(conf_path, "r")
if not f then
    return
end

local numeric_keys = {
    bitdepth = true,
    transform = true,
    vrr = true,
    sdrbrightness = true,
    sdrsaturation = true,
    max_luminance = true,
    min_luminance = true,
    max_avg_luminance = true,
    sdr_min_luminance = true,
    sdr_max_luminance = true,
    supports_wide_color = true,
    supports_hdr = true,
}

for raw_line in f:lines() do
    local line = trim(raw_line)
    if line ~= "" and not line:match("^#") then
        local rhs = line:match("^monitor%s*=%s*(.+)$")
        if rhs then
            local parts = {}
            for part in rhs:gmatch("[^,]+") do
                table.insert(parts, trim(part))
            end

            local output = parts[1]
            if output then
                if parts[2] == "disable" or parts[2] == "disabled" then
                    hl.monitor({
                        output   = output,
                        disabled = true,
                    })
                else
                    local spec = { output = output }
                    if parts[2] and parts[2] ~= "" then spec.mode = parts[2] end
                    if parts[3] and parts[3] ~= "" then spec.position = parts[3] end
                    if parts[4] and parts[4] ~= "" then
                        spec.scale = tonumber(parts[4]) or parts[4]
                    end

                    local i = 5
                    while i <= #parts do
                        local key = parts[i]
                        local val = parts[i + 1]
                        if key and val then
                            if numeric_keys[key] then
                                spec[key] = tonumber(val) or val
                            else
                                spec[key] = val
                            end
                            i = i + 2
                        else
                            i = i + 1
                        end
                    end

                    hl.monitor(spec)
                end
            end
        end
    end
end

f:close()
