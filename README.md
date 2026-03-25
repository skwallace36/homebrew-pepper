# homebrew-pepper

Homebrew tap for [Pepper](https://github.com/skwallace36/Pepper) — MCP server for iOS Simulator apps.

## Install

```bash
brew tap skwallace36/pepper
brew install pepper
```

Until a stable release is tagged, install from HEAD:

```bash
brew install --HEAD skwallace36/pepper/pepper
```

## After Installing

Add to your MCP client (Claude Code, Cursor, etc.):

```bash
claude mcp add pepper -- pepper-mcp
```

The dylib is not built by Homebrew — build it yourself:

```bash
make build   # from the cloned Pepper repo
```

Xcode must be installed.

## Maintainers

To build and upload bottles after tagging a release:

1. Push a `vX.Y.Z` tag to this repo — the `bottle.yml` workflow runs automatically.
2. Download the bottled artifacts from the release and add their SHA256s to `Formula/pepper.rb`.

To update Python resource SHA256s: the `update-resources.yml` workflow runs weekly and opens a PR when changes are found. Or run manually:

```bash
brew update-python-resources Formula/pepper.rb
```
