# Sourced by the Docker entrypoints before Postgres starts: everything worth keeping goes in the two volumes.

# Uploads, the key that opens saved API keys, and settings are written under the home folder
for d in "Library/Application Support/UniDocVerse" ".local/share/UniDocVerse" ".config/unidocverse"; do
  keep="/app/storage/home/$d"; live="$HOME/$d"
  [ -L "$live" ] && continue
  mkdir -p "$keep" "$live"
  cp -a --update=none "$live/." "$keep/"
  rm -rf "$live"
  ln -s "$keep" "$live"
done

# Debian's Postgres keeps its data outside the mounted folder; move it in on the first start
pgdata=/var/lib/postgresql/data/pg17
if [ ! -f "$pgdata/PG_VERSION" ]; then
  rm -rf "$pgdata.new"
  cp -a /var/lib/postgresql/17/main "$pgdata.new"
  mv "$pgdata.new" "$pgdata"
fi
chown -R postgres:postgres "$pgdata"
chmod 700 "$pgdata"
# Whole lines are replaced, so a second start does not turn 54321 into 543211
sed -i -E "s|^#?port = .*|port = 54321|; s|^#?data_directory = .*|data_directory = '$pgdata'|" \
  /etc/postgresql/17/main/postgresql.conf
