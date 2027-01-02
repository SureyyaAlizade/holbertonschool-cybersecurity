#!/bin/bash
[[ -d "$1" ]] || exit 1

dir="${1%/}"
mkdir -p "$dir/backups"

for file in "$dir"/*.log; do
    [[ -f "$file" ]] || continue
    name=$(basename "$file")
    if [[ $(stat -c%s "$file") -gt 1024 ]]; then
        gzip "$file" && mv "$file.gz" "$dir/backups/"
    else
        echo "Skipping small file: $name"
    fi
done
