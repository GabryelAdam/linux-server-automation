#script
#!/bin/bash

BACKUP_DIR="$HOME/devops-project/backups"
CURRENT_DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_FILE="backup_${CURRENT_DATE}.tar.gz"
SOURCE_DIR=$1

if [ "$#" -ne 1 ]; then
    echo "ERROR: Provide exactly one source directory" >&2
    exit 1
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "ERROR: DIRECTORY NOT EXIST" >&2
    exit 1
fi

if ! mkdir -p "$BACKUP_DIR"; then
    echo "ERROR: Cannot create backup folder" >&2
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
    exit 1
fi

echo
echo "SUCCES: Backup created"
echo

if tar -tzf "$BACKUP_DIR/$BACKUP_FILE" > /dev/null; then
	echo "SUCCESS: Backup verified"
else
	echo "ERROR: Backup verification failed"
	rm -- "$BACKUP_DIR/$BACKUP_FILE"
	exit 1
fi

echo
echo "File: ${BACKUP_FILE}"

# TODO: Implement backup retention policy
