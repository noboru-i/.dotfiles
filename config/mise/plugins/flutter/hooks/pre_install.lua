local release = require("release")

function PLUGIN:PreInstall(ctx)
    for _, r in ipairs(release.releases()) do
        if r.version == ctx.version then
            return {
                version = r.version,
                url = r.url,
                sha256 = r.sha256,
            }
        end
    end
    error("Flutter " .. ctx.version .. " is not available for "
        .. RUNTIME.osType .. "/" .. RUNTIME.archType)
end
