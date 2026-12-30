-- Run from the checkout with `lua tests/plugin.lua`. No network or mise state needed.
package.path = "lib/?.lua;" .. package.path
local version = "0.0.25"
local sha256 = string.rep("a", 64)
local release = { tag_name = "v" .. version, published_at = "2026-12-27T06:47:00Z", assets = {} }
local releases = {
    { tag_name = "v0.0.28", draft = true },
    { tag_name = "v0.0.27", prerelease = true },
    { tag_name = "v0.0.26", assets = {} },
    release,
}

local api = "https://api.github.com/repos/anomalyco/blood/releases"
local responses = { [api .. "?per_page=100&page=1"] = releases, [api .. "/tags/v" .. version] = release }
package.loaded.http = {
    get = function(request)
        return { status_code = 200, body = assert(responses[request.url], request.url) }
    end,
}
package.loaded.json = {
    decode = function(body)
        return body
    end,
}
package.loaded.file = {
    join_path = function(dir, name)
        return dir .. "/" .. name
    end,
}

dofile("metadata.lua")
dofile("hooks/available.lua")
dofile("hooks/pre_install.lua")
dofile("hooks/env_keys.lua")

local function install()
    return PLUGIN:PreInstall({ version = version })
end

local function expect_error(message)
    local ok, err = pcall(install)
    assert(not ok and err:find(message, 1, true), tostring(err))
end

local function check_platform(os, arch, suffix)
    RUNTIME = { osType = os, archType = arch }
    local name = "blood-" .. version .. "-" .. suffix
    local url = "https://example.org/" .. name
    local asset = { name = name, browser_download_url = url, digest = "sha256:" .. sha256 }
    release.assets = { { name = "api-sigs.tar.gz" }, asset }

    local versions = PLUGIN:Available()
    assert(#versions == 1 and versions[1].version == version and versions[1].created_at == release.published_at)
    local download = install()
    assert(download.url == url and download.sha256 == sha256 and download.version == version)
    local env = {}
    for _, entry in ipairs(PLUGIN:EnvKeys({ path = "install dir" })) do
        env[entry.key] = entry.value
    end
    assert(env.PATH == (os == "windows" and "install dir/bin" or "install dir"))
    assert(env.BLOOD_TOOLCHAIN == "local")
    return asset
end

check_platform("darwin", "arm64", "macos-arm64.tar.gz")
check_platform("windows", "amd64", "windows-x86_64.zip")
check_platform("linux", "arm64", "linux-arm64.tar.gz")
local asset = check_platform("linux", "amd64", "linux-x86_64.tar.gz")
asset.digest = nil
expect_error("SHA-256")
asset.digest = {}
expect_error("SHA-256")
asset.digest = "sha256:abc"
expect_error("SHA-256")
asset.digest = "sha256:" .. sha256
asset.browser_download_url = nil
expect_error("download URL")
release.assets = {}
expect_error("No Blood")
RUNTIME.envType = "musl"
expect_error("glibc")
RUNTIME = { osType = "darwin", archType = "amd64" }
expect_error("Unsupported Blood platform")
