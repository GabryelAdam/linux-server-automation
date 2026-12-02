#!/bin/bash

CURRENT_DATE=$(date +%Y-%m-%d_%H-%M-%S)
LOG_FILE="system_info_${CURRENT_DATE}.log"
DISK_USAGE=$(df -h / | tail -n 1 | awk '{print $5}' | tr -d '%')

RAM_INFO=$(free -m | head -n 2 | tail -n 1)
RAM_TOTAL=$(echo "$RAM_INFO" | awk '{print $2}')
RAM_AVAILABLE=$(echo "$RAM_INFO" | awk '{print $7}')
RAM_USAGE=$(((RAM_TOTAL - RAM_AVAILABLE) * 100 / RAM_TOTAL))

if ! SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; then
	echo "ERROR: Cannot determine script directory" >&2
	exit 1
fi

PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

LIB_FILE="$PROJECT_DIR/lib/common.sh"

if [[ ! -f "$LIB_FILE" || ! -r "$LIB_FILE" ]]; then
	echo "ERROR: $LIB_FILE NOT EXIST" >&2
	exit 1
fi

if ! source "$LIB_FILE"; then
	echo "ERROR: UNABLE TO LOAD LIBRARIES" >&2
	exit 1
fi

if ! declare -F cleanup_old_files > /dev/null ; then
	echo "ERROR: Required function not found" >&2
	exit 1
fi

CONFIG_FILE="$PROJECT_DIR/config/monitor.conf"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "ERROR: Configuration file does not exist" >&2
    exit 1
fi

if [ ! -r "$CONFIG_FILE" ]; then
    echo "${USER} NO PERMISSIONS" >&2
    exit 1
fi

if ! source "$CONFIG_FILE"; then
    echo "ERROR: Cannot read configuration file" >&2
    exit 1
fi

if [[ ! "$RETENTION_DAYS" =~ ^[1-9][0-9]*$ ]]; then
        echo "ERROR: Incorrect value RETENTION_DAYS in configuration file" >&2
        exit 1
fi

if [[ ! "$THRESHOLD" =~ ^[0-9]+$ ]]; then
    echo "ERROR: Incorrect value THRESHOLD in configuration file" >&2
    exit 1
fi

if [[ ! "$RAM_THRESHOLD" =~ ^[0-9]+$ ]]; then
    echo "ERROR: Incorrect value RAM_THRESHOLD in configuration file" >&2
    exit 1
fi

if [[ ! ( "$THRESHOLD" -ge 0 && "$THRESHOLD" -le 100 ) ]]; then
    echo "ERROR: Incorrect value THRESHOLD in configuration file" >&2
    exit 1
fi

if [[ ! ( "$RAM_THRESHOLD" -ge 0 && "$RAM_THRESHOLD" -le 100 ) ]]; then
    echo "ERROR: Incorrect value RAM_THRESHOLD in configuration file" >&2
    exit 1
fi

if ! mkdir -p "$LOG_DIR"; then
    echo "ERROR: Cannot create log directory" >&2
    exit 1
fi

if [ ! -w "$LOG_DIR" ]; then
    echo "${USER} NO PERMISSIONS" >&2
    exit 1
fi

if ! exec > "$LOG_DIR/$LOG_FILE"; then
    echo "ERROR: Cannot create log file" >&2
    exit 1
fi

function check_status() {
    if [ "$1" -gt "$2" ]; then
        echo "WARNING"
    else
        echo "OK"
    fi
}

STATUS=$(check_status "$DISK_USAGE" "$THRESHOLD")
STATUS_RAM=$(check_status "$RAM_USAGE" "$RAM_THRESHOLD")

echo "====== SYSTEM INFORMATION ======"
echo
echo "Current date:"
date
echo
echo "Current user:"
whoami
echo
echo "Hostname:"
hostname
echo
echo "System uptime:"
uptime -p
echo
echo "Kernel version:"
uname -r
echo
echo "Logical processors:"
nproc
echo 
echo "RAM usage:"
free -h
echo
echo "Disk usage:"
df -h /
echo
echo "Network interfaces:"
ip -br a
echo

echo "====== DISK MONITORING ======"
echo
echo "Disk usage: ${DISK_USAGE}%"
echo "Threshold: ${THRESHOLD}%"
echo "Status: ${STATUS}"
echo

echo "====== RAM MONITORING ======"
echo
echo "Total RAM: ${RAM_TOTAL} MiB"
echo "Available: ${RAM_AVAILABLE} MiB"
echo "RAM usage: ${RAM_USAGE}%"
echo "Threshold: ${RAM_THRESHOLD}%"
echo "Status: ${STATUS_RAM}"
echo
echo "====== END ======"
echo

echo "====== LOG RETENTION ======"
echo

if ! cleanup_old_files "$LOG_DIR" "system_info_*.log" "$RETENTION_DAYS"; then
	echo "ERROR: Logs retention failed" >&2
	exit 1
fi

echo
echo "SUCCESS: Logs retention completed"
