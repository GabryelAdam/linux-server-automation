#!/bin/bash

function cleanup_old_files() {

	if [ "$#" -ne 3 ]; then
		echo "ERROR: Provide exactly three arguments" >&2
		exit 1
	fi

	local FILE_DIR=$1
	local FILE_NAME=$2
	local RETENTION=$3

	if [ ! -d "$FILE_DIR" ]; then
		echo "ERROR: Directory not exist" >&2
		exit 1
	fi

	if [[ ! "$RETENTION" =~ ^[1-9][0-9]*$ ]]; then
		echo "ERROR: Incorrect value "$3"" >&2
		exit 1
	fi

	if ! find "$FILE_DIR" -maxdepth 1 -type f -name "$FILE_NAME" -mtime "+$((RETENTION - 1))" -print; >
        	echo "ERROR: $(basename "$FILE_DIR") retention failed" >&2
        	exit 1
	fi

}
