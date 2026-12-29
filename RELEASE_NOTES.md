## What's Changed

* **Tax review: amounts could be doubled.** On some files, totals from Form 8949 and Form 1099-B were counted twice. That showed differences that weren't there and made the amount at risk too high. Fixed. **If you used the capital gains check or the one-click return review before, run it again.** You don't need to upload your documents again.

**Updating a Docker container made with v0.1.12 or older?** Run the upgrade script before you remove it, because those versions keep your data inside the container:

```bash
curl -fsSLO https://raw.githubusercontent.com/bommavj/unidocverse/main/docker-upgrade.sh && bash docker-upgrade.sh unidocverse-app
```

## Downloads

* **Docker (Windows, Mac, Linux):** `docker pull bommavj/unidocverse:v0.1.14-lite`
* **macOS:** the Mac apps stay at [v0.1.12](https://github.com/bommavj/unidocverse/releases/tag/v0.1.12) and don't have this fix yet.

## Contributors

* @bommavj — design, development and release

**Full Changelog**: https://github.com/bommavj/unidocverse/compare/v0.1.13...v0.1.14 · [All versions since v0.1.0](https://github.com/bommavj/unidocverse/blob/main/CHANGELOG.md)
