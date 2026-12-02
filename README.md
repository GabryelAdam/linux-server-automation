# Linux Server Automation

## Overview

Linux Server Automation is a Bash-based project designed to automate system monitoring, backup creation and fiel retention on Linux systems.
The project reduces the need for manual system monitoring and backup management by automatically collecting system information, creating backups and removing outdated files.
It uses Linux, Bash scripting and Cron to automate routine system administration tasks.

## Features

- Automated Linux system monitoring
- Disk and RAM usage monitoring
- Configurable resource usage warning thresholds
- Automatic generation of system information reports
- Automated compressed backups using tar and gzip
- Backup archive verification
- Automatic retention of old backups and log files
- Task scheduling using Cron 
- External configuration file 
- Input and configuration validation
- Error handling with appropriate exit codes
- Shared Bash function library to reduce code duplication
- Dynamic path resolution for project portability

## Requirements

- Linux operating system (tested on Ubuntu)
- Bash shell
- Standard Linux utilities (df, free, date, dirname, basename, find)
- tar and gzip for backup creation and extraction
- Cron for automated task scheduling
- Git for cloning the repository
- Read permissions for source files and directories
- Write permissions for backup and log directories
Root privileges are not required to run the scripts under normal conditions


## Project Structure

```
linux-server-automation/
├── config/
│   ├── crontab.example
│   └── monitor.conf
├── lib/
│   └── common.sh
├── scripts/
│   ├── backup.sh
│   └── system_info.sh
├── test-data/
│   ├── file1.txt
│   ├── file2.txt
│   └── file3.txt
├── .gitignore
└── README.md
```

- `config/` - Configuration files and example Cron jobs
- `lib/` - Shared Bash functions
- `scripts/` - System monitoring and backup scripts
- `test-data/` - Sample files used for backup and restoration testing
- `backups/` - Automatically generated backup archives
- `logs/` - Automatically generated system monitoring reports
- `.gitignore` - Defines files and directories excluded from version control
- `README.md` - Project documentation

The `backups/` and `logs/` directories are created automatically when the scripts are executed.

## Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/GabryelAdam/linux-server-automation.git
   ```

2. Navigate to the project directory:

   ```bash
   cd linux-server-automation
   ```

3. Optionally,  make the scripts executable:

   ```bash
   chmod +x scripts/backup.sh scripts/system_info.sh
   ```
This step is not required when running the scripts using 'bash'
It is only necessary if you want to execute the scripts directly

## Usage

Run the following commands from the project root directory

### System Monitoring

```bash
bash scripts/system_info.sh
```

System monitoring reports are saved in the `logs/` directory

### Create a Backup

```bash
bash scripts/backup.sh test-data
```

Compressed backup archives are saved in the `backups/` directory

### List Backup Contents

```bash
tar -tzf backups/backup_FILENAME.tar.gz
```

### Restore a Backup

```bash
mkdir -p restore-test
tar -xzf backups/backup_FILENAME.tar.gz -C restore-test/
```

### Verify Restored Data

```bash
diff -r test-data/ restore-test/test-data/
```

An exit code of `0` indicates that no differences were found

Replace `backup_FILENAME.tar.gz` with the actual backup filename. Use an empty restoration directory to avoid conflicts with previously restored files.


## Configuration

System monitoring settings can be modified in the `config/monitor.conf` file

```bash
THRESHOLD=80
RAM_THRESHOLD=80
LOG_DIR="$PROJECT_DIR/logs"
RETENTION_DAYS=14
```

| Parameter | Description | Default value |
|---|---|---|
| `THRESHOLD` | Disk usage warning threshold (%) | 80 |
| `RAM_THRESHOLD` | RAM usage warning threshold (%) | 80 |
| `LOG_DIR` | Directory where monitoring reports are stored | `$PROJECT_DIR/logs` |
| `RETENTION_DAYS` | Number of days to retain monitoring reports | 14 |

### Configuration Rules

- Disk and RAM thresholds must be integers between 0 and 100
- Retention days must be a positive integer
- The log directory must be writable
- Invalid configuration values cause the script to terminate with an error message

Backup retention is configured separately using the `RETENTION_DAYS` variable in `scripts/backup.sh`

## Cron Automation

The project includes an example Cron configuration in `config/crontab.example`.

### Setup

1. Display the example configuration:

   ```bash
   cat config/crontab.example
   ```

2. Open the user's crontab:

   ```bash
   crontab -e
   ```

3. Copy the example configuration into the crontab without removing existing jobs.

4. Update the `PROJECT_DIR` variable with the absolute path to your project directory.

5. Adjust the backup source directory if necessary.

6. Save and close the editor.

7. Verify the scheduled tasks:

   ```bash
   crontab -l
   ```

8. Check the Cron service status:

   ```bash
   systemctl status cron
   ```

### Default Schedule

| Task | Schedule |
|---|---|
| System monitoring | Every 5 minutes |
| Backup creation | Every day at 9:00 PM |

Standard output and error messages are redirected to separate Cron log files.

Cron output logs are not covered by the automatic file retention mechanism and should be managed separately.

Restarting the Cron service is not required after updating the crontab.

## Error Handling

The scripts include error handling and validation mechanisms to improve reliability.

The following situations are handled:

- Invalid number of script arguments.
- Missing source directory.
- Failure to determine the project location.
- Missing or unreadable configuration files.
- Invalid configuration values.
- Missing or unreadable shared library.
- Missing required Bash functions.
- Failure to create backup or log directories.
- Backup creation or archive verification failure.
- File retention failure.

Error messages are redirected to standard error (stderr).

### Exit Codes

| Exit code | Description |
|---|---|
| `0` | Successful execution |
| `1` | Execution failure |

Resource usage warnings do not interrupt script execution.

## Testing

The project was manually tested on Ubuntu to verify its functionality, reliability, and portability.

| Test type | Description |
|---|---|
| Syntax testing | Bash syntax validation using `bash -n`. |
| Functional testing | Verification of monitoring and backup functionality. |
| Retention testing | Verification of automatic removal of outdated files. |
| Backup restoration | Archive extraction and data comparison using `diff -r`. |
| Regression testing | Verification of existing functionality after refactoring. |
| Portability testing | Execution from different working directories and project locations. |
| Error handling testing | Validation of error messages and exit codes. |
| Configuration testing | Verification of invalid configuration values and resource usage thresholds. |
| Cron testing | Verification of scheduled script execution. |

All testing was performed manually.
