-- Reads FVM's .fvmrc: {"flutter": "3.24.0", ...}
-- Accepts "3.24.0" and "3.24.0@beta" (the channel suffix is dropped).
-- "stable" maps to mise's "latest", which mise resolves from its cached
-- version list; this hook runs on every prompt, so it must not hit the network.
-- Other channels ("beta", "dev", "master") and git refs are not supported.
function PLUGIN:ParseLegacyFile(ctx)
    local file = require("file")
    local json = require("json")

    local ok, data = pcall(json.decode, file.read(ctx.filepath))
    if not ok or type(data) ~= "table" then
        error("cannot parse " .. ctx.filepath .. " as JSON")
    end
    local version = data.flutter or data.flutterSdkVersion
    if type(version) ~= "string" or version == "" then
        error(ctx.filepath .. " has no \"flutter\" version")
    end
    version = version:gsub("@.*$", "")

    if version == "stable" then
        version = "latest"
    elseif not version:match("^%d") then
        error("Flutter channel or ref \"" .. version .. "\" in " .. ctx.filepath
            .. " is not supported; pin a release version")
    end
    return { version = version }
end
