local http = require("http")
local json = require("json")

local M = {}

M.base_url = "https://storage.googleapis.com/flutter_infra_release/releases"

local os_names = { darwin = "macos", linux = "linux", windows = "windows" }
local arch_names = { amd64 = "x64", arm64 = "arm64" }

local function platform()
    local os_name = os_names[RUNTIME.osType] or error("unsupported OS: " .. tostring(RUNTIME.osType))
    local arch = arch_names[RUNTIME.archType] or error("unsupported architecture: " .. tostring(RUNTIME.archType))
    return os_name, arch
end

-- The release index for the target platform (RUNTIME), as published by Google.
function M.index()
    local os_name = platform()
    local url = M.base_url .. "/releases_" .. os_name .. ".json"
    local resp, err = http.get({ url = url })
    if err ~= nil then
        error("fetching " .. url .. " failed: " .. tostring(err))
    end
    if resp.status_code ~= 200 then
        error("fetching " .. url .. " failed: HTTP " .. resp.status_code)
    end
    return json.decode(resp.body)
end

-- "3.51.0-0.3.pre" -> { 3, 51, 0 }, rank 0 (prerelease), { 0, 3 }
-- "1.12.13+hotfix.9" -> { 1, 12, 13 }, rank 2 (hotfix), { 9 }
local function parse(version)
    local a, b, c, rest = version:match("^(%d+)%.(%d+)%.(%d+)(.*)$")
    if a == nil then
        return { 0, 0, 0 }, 1, {}
    end
    local rank = 1
    if rest:find("pre", 1, true) then
        rank = 0
    elseif rest:find("hotfix", 1, true) then
        rank = 2
    end
    local nums = {}
    for n in rest:gmatch("%d+") do
        table.insert(nums, tonumber(n))
    end
    return { tonumber(a), tonumber(b), tonumber(c) }, rank, nums
end

local function newer(x, y)
    local xm, xr, xn = parse(x)
    local ym, yr, yn = parse(y)
    for i = 1, 3 do
        if xm[i] ~= ym[i] then
            return xm[i] > ym[i]
        end
    end
    if xr ~= yr then
        return xr > yr
    end
    for i = 1, math.max(#xn, #yn) do
        local a, b = xn[i] or 0, yn[i] or 0
        if a ~= b then
            return a > b
        end
    end
    return false
end

-- One entry per version for the target architecture, newest first:
-- { version, channel, url, sha256, hash, created_at }
-- Old macOS releases have no arm64 build (dart_sdk_arch absent or x64);
-- they are kept so that they can still run under Rosetta.
function M.releases(index)
    index = index or M.index()
    local _, arch = platform()
    local by_version, order = {}, {}
    for _, r in ipairs(index.releases) do
        local r_arch = r.dart_sdk_arch
        local exact = r_arch == arch
        if exact or r_arch == nil or r_arch == "x64" then
            local version = r.version:gsub("^v", "")
            local current = by_version[version]
            if current == nil or (exact and not current.exact) then
                if current == nil then
                    table.insert(order, version)
                end
                by_version[version] = {
                    version = version,
                    channel = r.channel,
                    url = index.base_url .. "/" .. r.archive,
                    sha256 = r.sha256,
                    hash = r.hash,
                    created_at = r.release_date,
                    exact = exact,
                }
            end
        end
    end
    local result = {}
    for _, version in ipairs(order) do
        table.insert(result, by_version[version])
    end
    table.sort(result, function(x, y)
        return newer(x.version, y.version)
    end)
    return result
end

return M
