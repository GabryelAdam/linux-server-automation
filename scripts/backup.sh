#!/bin/bash

RETENTION_DAYS=5

if ! SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; then
	echo "ERROR: Cannot determine script directory" >&2
	exit 1
fi

PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$PROJECT_DIR/backups"
CURRENT_DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_FILE="backup_${CURRENT_DATE}.tar.gz"
LIB_FILE="$PROJECT_DIR/lib/common.sh"

if [ "$#" -ne 1 ]; then
    echo "ERROR: Provide exactly one source directory" >&2
    exit 1
fi

SOURCE_DIR=$1

if [ ! -d "$SOURCE_DIR" ]; then
    echo "ERROR: DIRECTORY NOT EXIST" >&2
    exit 1
fi

if ! mkdir -p "$BACKUP_DIR"; then
    echo "ERROR: Cannot create backup folder" >&2
    exit 1
fi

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

echo "====== BACKUP SYSTEM ======"
echo
echo
echo "Source: ${SOURCE_DIR}"
echo
echo "Creating backup ..."


if ! tar -czf "$BACKUP_DIR/$BACKUP_FILE" -C "$(dirname "$SOURCE_DIR")"  "$(basename "$SOURCE_DIR")"; then
	echo "ERROR: Cannot create backup" >&2
	rm -f -- "$BACKUP_DIR/$BACKUP_FILE"
	exit 1
fi

echo
echo "SUCCES: Backup created"
echo

if tar -tzf "$BACKUP_DIR/$BACKUP_FILE" > /dev/null; then
	echo "SUCCESS: Backup verified"
else
	echo "ERROR: Backup verification failed" >&2
	rm -- "$BACKUP_DIR/$BACKUP_FILE"
	exit 1
fi

echo
echo "File: ${BACKUP_FILE}"

echo
echo "====== BACKUP RETENTION ======"
echo

if ! cleanup_old_files "$BACKUP_DIR" "backup_*.tar.gz" "$RETENTION_DAYS"; then
	echo "ERROR: Function NOT WORK" >&2
	exit 1
fi

echo
echo "SUCCESS: Backup retention completed"
