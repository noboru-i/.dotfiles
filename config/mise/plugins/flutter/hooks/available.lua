local release = require("release")

function PLUGIN:Available(ctx)
    local result = {}
    for _, r in ipairs(release.releases()) do
        table.insert(result, {
            version = r.version,
            note = r.channel ~= "stable" and r.channel or nil,
            created_at = r.created_at,
        })
    end
    return result
end
