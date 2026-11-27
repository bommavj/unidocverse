## What's Changed

* **Agents that remember**: the automation agent now runs as a LangGraph graph and keeps long-term memory per organisation and sector. Each run saves what it learned (outcomes, failed tools, reasons a person rejected an action) and the next run starts with the most relevant of those facts.
* **Steadier agent runs**: the agent knows when it is on its last step, stops repeating the same tool call, and a run resumed after approval gets a fresh step budget. A rejection reason is now kept, so the agent knows why its action was turned down.
* **MCP over Streamable HTTP**: connect any current MCP client to `http://localhost:7979/mcp`. The older SSE address (`/mcp/sse`) still works for clients that need it.

## Downloads

* **macOS Lite (Apple Silicon, ~1.3 GB):** `unidocverse_0.1.10_arm64.dmg` below. On first launch choose a built-in model, your own Ollama, or a cloud key. macOS 14+, M1 or later, 16 GB memory.
* **macOS Full (offline, ~4.8 GB):** everything bundled, no downloads after install. **[Download Full v0.1.10](https://unidocverse-downloads.vijay-bomma.workers.dev/download/macos-full)** (also on [unidocverse.com](https://unidocverse.com/#download)).
* **Docker (Windows, Mac, Linux):** `docker pull bommavj/unidocverse:v0.1.10-lite`.

Verify the download: `shasum -a 256 unidocverse_0.1.10_arm64.dmg` and compare with the attached `.sha256`. Signed with a Developer ID and notarized by Apple.

## Contributors

* @bommavj — design, development and release

**Full Changelog**: https://github.com/bommavj/unidocverse/compare/v0.1.9...v0.1.10 · [All versions since v0.1.0](https://github.com/bommavj/unidocverse/blob/main/CHANGELOG.md)
