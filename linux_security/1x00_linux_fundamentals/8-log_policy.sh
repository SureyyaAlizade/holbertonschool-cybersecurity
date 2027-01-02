
#!/bin/bash
# Keep logs readable by a service group without ACLs.
# Usage: sudo ./8-log_policy.sh [log_dir] [group]
set -euo pipefail
 
LOG_DIR="${1:-/var/log/app}"
GROUP="${2:-www-data}"
CONF="/etc/logrotate.d/app"
LOG_DIR="${LOG_DIR%/}"
 
die() { echo "Error: $*" >&2; exit 1; }
 
[[ $EUID -eq 0 ]] || die "run as root"
[[ "$LOG_DIR" == /?* ]] || die "log directory must be an absolute path other than /"
getent group "$GROUP" >/dev/null || die "group '$GROUP' does not exist"
 
# Directory: root:GROUP, SGID, no access for others (2750)
mkdir -p "$LOG_DIR"
find "$LOG_DIR" -type d -exec chown "root:$GROUP" {} + -exec chmod u=rwx,g=rxs,o= {} +
 
# Fix logs that already exist
find "$LOG_DIR" -type f -exec chown "root:$GROUP" {} + -exec chmod 0640 {} +
 
# Logrotate: new logs are created as root:GROUP 0640
cat > "$CONF" <<CONFIG
$LOG_DIR/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 root $GROUP
    sharedscripts
    postrotate
        find "$LOG_DIR" -maxdepth 1 -type f -name '*.log*' -exec chown root:$GROUP {} + -exec chmod 0640 {} +
    endscript
}
CONFIG
chown root:root "$CONF"
chmod 0644 "$CONF"
 
echo "Policy applied to $LOG_DIR (group: $GROUP)"
