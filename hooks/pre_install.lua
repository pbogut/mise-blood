local blood = require("blood")

function PLUGIN:PreInstall(ctx)
    local version = ctx.version
    if not version:match("^%d+%.%d+%.%d+$") then
        error("Expected a Blood version like 0.0.25, got " .. version, 0)
    end
    local release = blood.releases("/tags/v" .. version)
    local asset = blood.asset(release, version)
    if not asset then
        error("No Blood " .. version .. " archive for " .. RUNTIME.osType .. "-" .. RUNTIME.archType, 0)
    end
    local url = asset.browser_download_url
    if type(url) ~= "string" or not url:match("^https://%S+$") then
        error("Missing or invalid download URL for " .. asset.name, 0)
    end
    local sha256 = type(asset.digest) == "string" and asset.digest:match("^sha256:(%x+)$")
    if not sha256 or #sha256 ~= 64 then
        error("Missing or invalid SHA-256 for " .. asset.name, 0)
    end
    return { version = version, url = url, sha256 = sha256 }
end
