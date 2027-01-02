#!/bin/bash
# 0-logging.sh: send all stdout and stderr to the log file given as $1

exec > "${1:-execution.log}" 2>&1

echo "Starting Task"
echo "Doing Work"
echo "Error: Work Failed" >&2
