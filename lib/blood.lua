local http = require("http")
local json = require("json")

local blood = {}
local archives = {
    ["linux-amd64"] = "linux-x86_64.tar.gz",
    ["linux-arm64"] = "linux-arm64.tar.gz",
    ["darwin-arm64"] = "macos-arm64.tar.gz",
    ["windows-amd64"] = "windows-x86_64.zip",
}

function blood.releases(path)
    local response = http.get({ url = "https://api.github.com/repos/anomalyco/blood/releases" .. path })
    if response.status_code ~= 200 then
        error("Fetching Blood releases" .. path .. " failed: HTTP " .. response.status_code, 0)
    end
    return json.decode(response.body)
end

function blood.asset(release, version)
    local platform = RUNTIME.osType .. "-" .. RUNTIME.archType
    if RUNTIME.osType == "linux" and RUNTIME.envType == "musl" then
        error("Blood's Linux releases require glibc", 0)
    end
    if not archives[platform] then
        error("Unsupported Blood platform: " .. platform, 0)
    end
    local filename = "blood-" .. version .. "-" .. archives[platform]
    for _, asset in ipairs(release.assets) do
        if asset.name == filename then
            return asset
        end
    end
end

return blood
