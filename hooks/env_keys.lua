function PLUGIN:EnvKeys(ctx)
    local bin = ctx.path
    if RUNTIME.osType == "windows" then
        bin = require("file").join_path(ctx.path, "bin")
    end
    return {
        { key = "PATH", value = bin },
        { key = "BLOOD_TOOLCHAIN", value = "local" },
    }
end
