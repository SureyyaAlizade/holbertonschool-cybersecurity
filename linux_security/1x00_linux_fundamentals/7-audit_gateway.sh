#!/bin/bash
# Give one user read access to one file through a fixed sudo wrapper.
set -euo pipefail

WRAPPER=/usr/local/bin/audit-read-secret
TARGET=/var/www/html/secret_config.php
SUDOERS=/etc/sudoers.d/audit-read-secret

[[ $EUID -eq 0 ]] || { echo "Run as root." >&2; exit 1; }
[[ $# -eq 1 ]] || { echo "Usage: $0 <username>" >&2; exit 1; }
AUDIT_USER=$1

# Block sudoers injection (spaces, commas, ALL, newlines)
[[ $AUDIT_USER =~ ^[a-z_][a-z0-9_-]*$ ]] || { echo "Invalid username." >&2; exit 1; }
id "$AUDIT_USER" >/dev/null 2>&1 || { echo "User does not exist." >&2; exit 1; }

# Wrapper: fixed path, no arguments, does not follow a symlink
cat > "$WRAPPER" << 'WRAP'
#!/bin/sh
exec /bin/dd if=/var/www/html/secret_config.php iflag=nofollow status=none
WRAP
chown root:root "$WRAPPER"
chmod 0755 "$WRAPPER"

# Validate the sudoers rule before installing it
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
printf '%s ALL=(root) NOPASSWD: %s ""\n' "$AUDIT_USER" "$WRAPPER" > "$TMP"
visudo -cf "$TMP" >/dev/null
install -o root -g root -m 0440 "$TMP" "$SUDOERS"

echo "Done: $AUDIT_USER can run 'sudo $WRAPPER' to read $TARGET"
