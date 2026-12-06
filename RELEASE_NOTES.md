## What's Changed

* **More tax forms read correctly**: 1099-SA is no longer mistaken for 1099-S. 1099-SA, 5498-SA, SSA-1099 and Schedules A, B, C, D, E and SE are now classified and read, with field prompts for 1099-K/G, 1098, 1098-T/E and 1095.
* **Clients from documents, with your approval**: a policy for someone who isn't a client yet proposes the new client with every field filled in. You approve it; nothing is typed by hand. Business names keep their LLC, PC or Inc.
* **Insurance fixes**: commission statements and agency settings are kept per organisation; COIs are valid no longer than the policies they cover; dec-page limits are read from the page text when tables are missing; lapsed policies include those past expiry.
* **Watch folders keep working**: they resume after a restart and run as the person who added them.
* **Renewal emails** work with SSL, STARTTLS and servers that need no login.
* **Better answers**: "highest" and "lowest" questions read every document of that type, and names in a question find the matching files first.
* **Immigration**: approval notices, I-94s, green cards and passports read more dates and names.
* **Forms benchmark**: a test set of real IRS forms (`tests/eval/forms_bench`) measures how well each form is read.

## Downloads

* **macOS Lite (Apple Silicon, ~1.3 GB):** `unidocverse_0.1.11_arm64.dmg` below. On first launch choose a built-in model, your own Ollama, or a cloud key. macOS 14+, M1 or later, 16 GB memory.
* **macOS Full (offline, ~4.8 GB):** everything bundled, no downloads after install. **[Download Full v0.1.11](https://unidocverse-downloads.vijay-bomma.workers.dev/download/macos-full)** (also on [unidocverse.com](https://unidocverse.com/#download)).
* **Docker (Windows, Mac, Linux):** `docker pull bommavj/unidocverse:v0.1.11-lite`.

Verify the download: `shasum -a 256 unidocverse_0.1.11_arm64.dmg` and compare with the attached `.sha256`. Signed with a Developer ID and notarized by Apple.

## Contributors

* @bommavj — design, development and release

**Full Changelog**: https://github.com/bommavj/unidocverse/compare/v0.1.10...v0.1.11 · [All versions since v0.1.0](https://github.com/bommavj/unidocverse/blob/main/CHANGELOG.md)
