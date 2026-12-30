local blood = require("blood")

function PLUGIN:Available()
    local versions = {}
    local page = 1
    repeat
        local releases = blood.releases("?per_page=100&page=" .. page)
        for _, release in ipairs(releases) do
            local version = release.tag_name:match("^v(%d+%.%d+%.%d+)$")
            if version and not release.draft and not release.prerelease and blood.asset(release, version) then
                table.insert(versions, { version = version, created_at = release.published_at })
            end
        end
        page = page + 1
    until #releases < 100
    return versions
end
