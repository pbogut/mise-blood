# mise-blood

Install the [Blood compiler](https://github.com/anomalyco/blood) with [mise](https://mise.jdx.dev/).

## Install

```sh
mise plugins install blood https://github.com/pbogut/mise-blood.git
```

To use a local checkout, run `mise plugins link blood .` from this directory instead.

## Use Blood

In your Blood project:

```sh
mise ls-remote blood
mise use blood@0.0.25
mise exec -- blood --version
```

`mise use` records the version in `mise.toml`. With mise activated in your shell,
you can run `blood` directly. For a new project, use `mise use blood@latest`.

The plugin sets `BLOOD_TOOLCHAIN=local` so Blood runs the compiler mise selected.
If `workspace.blood` or `package.blood` pins a toolchain, choose the same version
in mise. Blood's automatic toolchain switching is disabled while the plugin is active.

## Platforms

The plugin lists stable releases with a matching archive. Mise verifies each
download against the SHA-256 digest from GitHub before extracting it.

- Linux x86_64 and arm64: glibc 2.27+ and Clang 16+. Check Blood's
  [CPU requirements](https://github.com/anomalyco/blood#get-started) on older systems.
- macOS 15+ on Apple Silicon: Xcode Command Line Tools.
- Windows x86_64: experimental. See [Blood's Windows guide](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md).

For offline plugin tests, run `lua tests/plugin.lua` from the plugin root.
