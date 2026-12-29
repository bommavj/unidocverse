# UniDocVerse private cloud

One customer, one VM. Nothing is shared between customers: database, documents, keys and backups are separate.

```
Team browsers ──443──▶ Caddy (HTTPS) ──▶ app ──▶ Postgres + pgvector
                                          └────▶ Ollama
                       └ only open port ┘   └ no route to the internet ┘
```

| File | What it does |
|---|---|
| `provision.sh` | Turns a fresh Ubuntu 24.04 VM into a customer server |
| `udv` | Everyday commands: status, backup, restore-test, restore, update |
| `docker-compose.yml` | The four services, pinned by version and digest |
| `docker-compose.cloud-model.yml` | Opens internet access for the app, only with the customer's written consent |
| `Dockerfile` | The app image; OCR models are inside, so scans are read offline |

## New customer

1. **Build and push the app image** (once per release, from the repository root):

   ```bash
   docker buildx build --platform linux/amd64 -f private-cloud/Dockerfile -t bommavj/unidocverse:v0.1.14-cloud --push .
   ```

2. **Create the VM**: Ubuntu 24.04, 32 GB RAM, 8 or more CPUs, 200 GB encrypted disk, your SSH key added.
3. **DNS**: an A record `customer.unidocverse.com` to the VM. In Cloudflare choose **DNS only** (grey cloud). With the orange cloud the certificate cannot be issued, and Cloudflare would see the documents.
4. **Backup bucket**: a private S3-compatible bucket with a different provider than the VM, and a key that opens only that bucket.
5. **Run it** on the VM, with this folder copied to `/opt/unidocverse`:

   ```bash
   sudo UDV_IMAGE=bommavj/unidocverse:v0.1.14-cloud RESTIC_REPOSITORY=s3:https://ENDPOINT/BUCKET/customer ./provision.sh customer
   ```

   Add `--tailscale` (after `tailscale up`) to close public SSH completely.
6. **Save the backup password** it prints in your password manager. Without it the backups cannot be opened.
7. Give the customer the address and the one-time password through two different channels. The first sign-in makes them choose their own.

## Ready for customer documents?

Do not load real documents until every line is true.

- [ ] `./udv status` lists only port 443
- [ ] From another network, `nmap -Pn <vm-ip>` shows only 443 (and 22 without Tailscale)
- [ ] The one-time password no longer signs in
- [ ] `./udv restore-test` ends with "Restore test passed"
- [ ] The backup password is in your password manager
- [ ] `BACKUP_PING_URL` in `.env` points to a monitor that alerts you when a daily ping is missing
- [ ] An outside uptime monitor watches `https://<domain>/health`

## Running it

| When | What |
|---|---|
| Daily, automatic | Encrypted backup at 02:30; keeps 14 daily, 8 weekly, 6 monthly |
| Weekly, automatic | Newest backup is rebuilt in a throwaway database and every table's row count compared |
| Weekly, automatic | Ubuntu security updates (installed daily; reboot the VM when it asks) |
| Monthly | `./udv status`: disk below 80%, latest backup is from today |
| Each release | `./udv update <image>` (backs up first) |
| Every 6 months | Full drill: a new VM with `provision.sh <customer> --restore` |

**The VM is lost:** create a new one, point DNS at it, and run `provision.sh <customer> --restore` with the same `RESTIC_REPOSITORY` and `RESTIC_PASSWORD=<saved password>`.

**A customer leaves:** export their data, delete the VM, delete the bucket, and confirm in writing. Until the bucket is deleted, a document they erased can remain in backups for up to 6 months; say so in the contract.

## Cloud models

By default the app cannot reach the internet, so documents cannot leave the VM. Email sending, web search and QuickBooks/Salesforce are off for the same reason. With the customer's written consent:

```bash
./udv internet on
```

They then add their own API key in Integrations. `./udv internet off` closes it again.

## Sizing and price

| Plan | VM | Price |
|---|---|---|
| Pilot | 32 GB RAM, CPU, 7B model | $999 once |
| Private cloud | same, with hosting, backups, updates, support | about $399 a month |
| Better reasoning | more RAM or a GPU | quote separately, above $399 |

A CPU-only 7B model answers slowly. Time it on the real VM with the customer's kind of documents before promising a speed.
