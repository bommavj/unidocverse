## What's Changed

* **Use your documents from Claude, Cursor and other AI agents**: the built-in MCP server now works end to end. Before, every tool timed out and had no sign-in; now each tool runs in the background and uses the API token you connect with, so the agent sees only your documents.
* **Read-only stays read-only**: a Read token can search and answer through MCP but cannot create, change or send anything. Use a Write token to let the agent act (actions still go through approvals).
* **Setup guide**: the README shows the config for Cursor, Claude Code and Claude Desktop (Settings → API tokens, then `http://localhost:7979/mcp` with `Authorization: Bearer <token>`).

## Downloads

* **macOS Lite (Apple Silicon, ~1.3 GB):** `unidocverse_0.1.12_arm64.dmg` below. On first launch choose a built-in model, your own Ollama, or a cloud key. macOS 14+, M1 or later, 16 GB memory.
* **macOS Full (offline, ~4.8 GB):** everything bundled, no downloads after install. **[Download Full v0.1.12](https://unidocverse-downloads.vijay-bomma.workers.dev/download/macos-full)** (also on [unidocverse.com](https://unidocverse.com/#download)).
* **Docker (Windows, Mac, Linux):** `docker pull bommavj/unidocverse:v0.1.12-lite`.

Verify the download: `shasum -a 256 unidocverse_0.1.12_arm64.dmg` and compare with the attached `.sha256`. Signed with a Developer ID and notarized by Apple.

## Contributors

* @bommavj — design, development and release

**Full Changelog**: https://github.com/bommavj/unidocverse/compare/v0.1.11...v0.1.12 · [All versions since v0.1.0](https://github.com/bommavj/unidocverse/blob/main/CHANGELOG.md)
