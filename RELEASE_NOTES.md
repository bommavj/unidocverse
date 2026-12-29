## What's Changed

**Docker users: run the upgrade script before you remove your old container.** Versions up to v0.1.12 kept the database and your original files inside the container, so removing it deletes them:

```bash
curl -fsSLO https://raw.githubusercontent.com/bommavj/unidocverse/main/docker-upgrade.sh && bash docker-upgrade.sh unidocverse-app
```

It copies everything into your Docker volumes, works even if the container no longer starts, and keeps the old one as a spare.

* **Your data survives updates**: the database, original files, saved API keys and settings are now kept in the Docker volumes.
* **Restarts work**: after a restart or reboot, the Docker version failed to start. Fixed.
* **Intel/AMD**: fixed a mismatch between two AI libraries that could stop the app from starting.
* **Security: the chatbot needs a sign-in**: on a server others could reach, anyone could ask the chatbot about your documents without an account. Every chatbot call now needs a signed-in user, so the embedded chat widget no longer answers anonymous website visitors. If your server is reachable by others, update now.
* **Fewer password guesses**: sign-in attempts are limited to 20 a minute.
* **Private cloud kit**: `private-cloud/` sets up one isolated server per customer, with HTTPS, encrypted backups and a restore test. Try it with test documents first.

## Downloads

* **Docker (Windows, Mac, Linux):** `docker pull bommavj/unidocverse:v0.1.13-lite`
* **macOS:** this release changes the Docker version only. The Mac apps stay at [v0.1.12](https://github.com/bommavj/unidocverse/releases/tag/v0.1.12).

## Contributors

* @bommavj — design, development and release

**Full Changelog**: https://github.com/bommavj/unidocverse/compare/v0.1.12...v0.1.13 · [All versions since v0.1.0](https://github.com/bommavj/unidocverse/blob/main/CHANGELOG.md)
