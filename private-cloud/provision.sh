#!/bin/bash
# Turn a fresh Ubuntu 24.04 VM into one customer's UniDocVerse server. Safe to run again.
#
#   sudo UDV_IMAGE=bommavj/unidocverse:<version>-cloud \
#        RESTIC_REPOSITORY=s3:https://<endpoint>/<bucket>/<tenant> \
#        ./provision.sh <tenant> [--domain host] [--tailscale] [--restore]
#
# --restore rebuilds a lost server: also set RESTIC_PASSWORD to the saved backup password.
#
# Before running: point <tenant>.unidocverse.com at this VM (in Cloudflare: "DNS only", grey cloud),
# and make a private bucket for the backups with a key that opens only that bucket.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
say() { printf '\n== %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

tenant=${1:-}; shift || true
domain="$tenant.unidocverse.com"; tailscale=0; restore=0
while [ $# -gt 0 ]; do case $1 in
  --domain) domain=$2; shift 2 ;;
  --tailscale) tailscale=1; shift ;;
  --restore) restore=1; shift ;;
  *) die "unknown option $1" ;;
esac; done
[ -n "$tenant" ] || die "usage: sudo ./provision.sh <tenant> [--domain host] [--tailscale] [--restore]"
[ "$(id -u)" = 0 ] || die "run with sudo"
. /etc/os-release; [ "$ID" = ubuntu ] || die "this script supports Ubuntu"
mem=$(awk '/MemTotal/ {print int($2/1048576)}' /proc/meminfo)
[ "$mem" -ge 30 ] || [ "${ALLOW_SMALL:-0}" = 1 ] || die "this VM has ${mem} GB RAM; 32 GB is needed (ALLOW_SMALL=1 to go on)"

if [ ! -f .env ]; then
  [ -n "${RESTIC_REPOSITORY:-}" ] || die "set RESTIC_REPOSITORY: no customer server runs without backups"
  [ $restore = 0 ] || [ -n "${RESTIC_PASSWORD:-}" ] || die "set RESTIC_PASSWORD to the saved backup password"
  if [[ $RESTIC_REPOSITORY == s3:* && -z ${AWS_ACCESS_KEY_ID:-} ]]; then
    read -rp  "Backup bucket key ID: " AWS_ACCESS_KEY_ID
    read -rsp "Backup bucket secret (not shown): " AWS_SECRET_ACCESS_KEY; echo
    export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY
  fi
  ./udv init "$tenant" "$domain"
fi

say "System packages and automatic security updates"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq docker.io docker-compose-v2 ufw unattended-upgrades curl openssl >/dev/null
printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/20auto-upgrades
systemctl enable --now docker

say "Admin access: SSH keys only"
admin_home=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)
if [ -s "$admin_home/.ssh/authorized_keys" ]; then
  # 00- so it is read before cloud-init's file: sshd keeps the first value it sees
  printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin prohibit-password\n' \
    > /etc/ssh/sshd_config.d/00-udv.conf
  sshd -t && systemctl reload ssh
else
  die "no SSH key in $admin_home/.ssh/authorized_keys; add one first, or turning passwords off would lock you out"
fi

say "Firewall"
ufw default deny incoming >/dev/null; ufw default allow outgoing >/dev/null
ufw allow 443/tcp >/dev/null
if [ $tailscale = 1 ]; then
  tailscale ip -4 >/dev/null 2>&1 || die "install Tailscale and run 'tailscale up' first, then run this again"
  ufw allow in on tailscale0 to any port 22 proto tcp >/dev/null
  ufw delete allow 22/tcp >/dev/null 2>&1 || true
else
  ufw allow 22/tcp >/dev/null
fi
ufw --force enable; ufw status

say "Downloading the app and the language model"
docker compose pull -q
./udv pull-model
say "Starting"
./udv start

# Before any backup: a backup of the empty server would become the newest one
[ $restore = 0 ] || ./udv restore

say "Daily backup and weekly restore test"
unit() {   # name, command, schedule
  printf '[Unit]\nDescription=UniDocVerse %s\nAfter=docker.service\n[Service]\nType=oneshot\nExecStart=%s/udv %s\n' "$2" "$PWD" "$2" > "/etc/systemd/system/$1.service"
  printf '[Unit]\nDescription=UniDocVerse %s\n[Timer]\nOnCalendar=%s\nRandomizedDelaySec=20m\nPersistent=true\n[Install]\nWantedBy=timers.target\n' "$2" "$3" > "/etc/systemd/system/$1.timer"
}
unit udv-backup backup '*-*-* 02:30'
unit udv-restore-test restore-test 'Sun *-*-* 04:30'
systemctl daemon-reload
systemctl enable --now udv-backup.timer udv-restore-test.timer
./udv backup
./udv restore-test

secret() { sed -n "s/^$1=//p" .env; }
if [ $restore = 1 ]; then
  echo; echo "$tenant is restored at https://$(secret DOMAIN). Everyone signs in with the password they had."
  exit
fi
cat <<EOF

$tenant is live at https://$(secret DOMAIN)

  Sign in as:          admin
  One-time password:   $(secret UDV_ADMIN_SETUP_PASSWORD)
  (the first sign-in asks for a new password; this one then stops working)

  Backup password:     $(secret RESTIC_PASSWORD)
  SAVE THIS in your password manager now, with the bucket name. If this VM is lost, the backups
  cannot be opened without it.
EOF
