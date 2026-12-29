#!/bin/bash
# Move your data out of a UniDocVerse Docker container made with v0.1.12 or older, so the new version finds it.
# Those versions kept the database and original files inside the container, not in the volumes.
#
#   bash docker-upgrade.sh [container name]        (default: unidocverse-app)
#
# Works on stopped containers and ones that keep restarting. Nothing is deleted: the old container is
# kept as <name>-old.
set -euo pipefail
old=${1:-unidocverse-app}
image=${UDV_IMAGE:-bommavj/unidocverse:lite}
die() { echo "ERROR: $*" >&2; exit 1; }

docker inspect "$old" >/dev/null 2>&1 || die "no container named $old. See yours with: docker ps -a"
volume() {   # the volume (or folder) the container has at this path, else the default name
  local v; v=$(docker inspect -f "{{range .Mounts}}{{if eq .Destination \"$1\"}}{{if .Name}}{{.Name}}{{else}}{{.Source}}{{end}}{{end}}{{end}}" "$old")
  echo "${v:-$2}"
}
pg=$(volume /var/lib/postgresql/data unidocverse_pgdata)
storage=$(volume /app/storage unidocverse_storage)
in_volumes() { docker run --rm -i -v "$pg":/pg -v "$storage":/storage --entrypoint bash "$image" -euo pipefail -c "$1"; }

docker image inspect "$image" >/dev/null 2>&1 || docker pull "$image"
in_volumes '[ ! -e /pg/pg17 ]' || die "volume $pg already has a database; nothing changed"

echo "Stopping $old and copying its data..."
docker update --restart no "$old" >/dev/null
docker stop "$old" >/dev/null
docker cp "$old":/var/lib/postgresql/17/main - |
  in_volumes 'rm -rf /pg/pg17.new; mkdir /pg/pg17.new; tar -x -C /pg/pg17.new --strip-components=1; test -s /pg/pg17.new/PG_VERSION'
for d in "Library/Application Support/UniDocVerse" ".local/share/UniDocVerse" ".config/unidocverse"; do
  docker cp "$old":"/root/$d" - 2>/dev/null |
    in_volumes "mkdir -p '/storage/home/$d'; tar -x -C '/storage/home/$d' --strip-components=1" 2>/dev/null ||
    echo "  (nothing to copy from $d)"
done
in_volumes 'mv /pg/pg17.new /pg/pg17'      # last, so an interrupted copy is never taken for a finished one
docker rename "$old" "$old-old"

echo "Done. Start the new version with the docker run command from the README, using these volumes:"
echo "  -v $pg:/var/lib/postgresql/data -v $storage:/app/storage"
echo "When you have checked your documents are there, remove the old container: docker rm $old-old"
