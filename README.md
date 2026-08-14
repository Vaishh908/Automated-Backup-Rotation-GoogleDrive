# Automated Backup and Rotation Script with Google Drive Integration

## Project Overview

The **Automated Backup and Rotation Script with Google Drive Integration** is a Linux-based backup automation project designed to protect important project files hosted on a GitHub repository or server.

The project uses a Bash script to automatically create timestamped ZIP archives of a specified project directory. The generated backups are stored locally using a structured `YYYY/MM/DD` directory format and are uploaded to a designated Google Drive folder using the `rclone` command-line tool.

The script also implements a backup rotation strategy for daily, weekly, and monthly backups. Older backups are automatically removed according to configurable retention policies.

After a successful backup and Google Drive upload, the script sends a POST notification using `cURL` to a configured webhook. Detailed logs are generated to track backup creation, upload status, rotation status, notification status, and the final result.

The complete workflow can be automated using Linux Cron.

---

# Objectives

The main objectives of this project are:

- Back up a specified project directory.
- Create ZIP archives of the project.
- Generate timestamped backup filenames.
- Store backups using a structured date-based directory.
- Upload backups to Google Drive.
- Use `rclone` for Google Drive CLI integration.
- Implement daily backup rotation.
- Implement weekly backup rotation.
- Implement monthly backup rotation.
- Automatically delete older backups.
- Maintain detailed backup logs.
- Send a cURL notification after successful backup.
- Provide a `--no-notify` option.
- Automate the backup process using Cron.
- Keep retention settings configurable.

---

# Features

- Automated project backup
- ZIP archive creation
- Timestamped filenames
- Date-based backup directories
- Google Drive cloud backup
- rclone CLI integration
- Daily retention
- Weekly retention
- Monthly retention
- Automatic backup rotation
- Backup deletion
- Backup logging
- Cron logging
- cURL webhook notification
- `--no-notify` option
- Cron-based scheduling
- Configurable backup settings

---

# Technology Stack

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Backup execution environment |
| Bash | Automation script |
| ZIP | Backup compression |
| rclone | Google Drive integration |
| Google Drive | Cloud backup storage |
| Cron | Backup scheduling |
| cURL | Webhook notification |
| GitHub | Project source repository |

---

# Project Architecture

<img width="1536" height="1024" alt="ChatGPT Image Aug 14, 2026, 07_52_00 PM" src="https://github.com/user-attachments/assets/9541fb5b-dd5b-4982-8493-988bf7d93c69" />

---

# Prerequisites

The following requirements are needed:

- Ubuntu Linux or another Linux-based system
- GitHub project/source directory
- Internet connectivity
- Google account with Google Drive
- Google Cloud project for OAuth credentials
  - bash
  - zip
 - curl
 - rclone
 - cron

Install the required packages:

sudo apt update
sudo apt install zip unzip curl -y

Verify the tools:

- bash --version
- zip -v
- curl --version
- rclone version

---

# Technologies used 

Technology	Purpose
Ubuntu Linux	Backup execution environment
Bash	Automation and backup scripting
ZIP	Compressing project files
rclone	Google Drive integration
Google Drive	Cloud backup storage
Cron	Scheduled backup execution
cURL	Webhook notification
GitHub	Source project storage
AWS EC2	Server environment

---

# Installation

# Step 1: Create the Project Directory

Create the backup project directory:

mkdir -p ~/backup-project
cd ~/backup-project

Place the backup script inside this directory:

backup_script.sh

---

# Step 2: Make the Script Executable

chmod +x backup_script.sh

---

# Step 3: Install rclone
curl https://rclone.org/install.sh | sudo bash

Verify:

rclone version

---

# Step 4: Configure Google Drive

Run:

rclone config

Create a new remote:

n) New remote

Enter:

name> gdrive

Select:

Storage> drive

Configure the Google OAuth Client ID and Client Secret.

For the Drive scope:

scope> 1

Leave the service account field empty:

service_account_file>

Select:

Edit advanced config?
n

Because the backup is running on an EC2 server without a browser, use remote authentication:

rclone config reconnect gdrive:

Select:

n

Run the generated rclone authorize command on a computer with a browser, complete Google authentication, and paste the resulting config_token back into the EC2 terminal.

Verify the remote:

rclone listremotes

Expected:

gdrive:

Test Google Drive:

rclone lsd gdrive:

---

# Step 5: Create Google Drive Backup Folder

rclone mkdir gdrive:BackupFolder

The backup destination is:

gdrive:BackupFolder

---

# Step 6: Configure the Script

The main configuration includes:

PROJECT_NAME="MyProject"


SOURCE_DIR="$HOME/github-project"


BACKUP_BASE="$HOME/backups/$PROJECT_NAME"


LOG_FILE="$BACKUP_BASE/backup.log"


RCLONE_REMOTE="gdrive:BackupFolder"


WEBHOOK_URL="https://webhook.site/your-unique-url"


DAILY_RETENTION=7
WEEKLY_RETENTION=4
MONTHLY_RETENTION=3


NOTIFY=true

Change these values according to your project.

---

# Step 7: Run the Backup Manually

./backup_script.sh

To disable the webhook notification:

./backup_script.sh --no-notify

---

# Step 8: Configure Cron

Open the crontab:

crontab -e

Example daily schedule:

0 2 * * * /home/ubuntu/backup-project/backup.sh >> /home/ubuntu/backups/MyProject/cron.log 2>&1

Verify:

crontab -l

During testing, the following schedule was used:

*/5 * * * * /home/ubuntu/backup-project/backup.sh >> /home/ubuntu/backups/MyProject/cron.log 2>&1

This runs the backup every five minutes.

---

# Project Structure

Automated-Backup-Rotation-GoogleDrive/
│
├── backup_script.sh
├── README.md
├── .gitignore
│
└── screenshots/
    ├── 01-project-directory.png
    ├── 02-timestamped-backup.png
    ├── 03-google-drive-upload.png
    ├── 04-backup-log.png
    ├── 05-backup-rotation.png
    ├── 06-cron-config.png
    ├── 07-cron-execution.png
    └── 08-webhook-notification.png

## Local backup storage:

~/backups/MyProject/
│
├── backup.log
├── cron.log
│
└── 2026/
    └── 08/
        └── 14/
            ├── MyProject_20260814_123657.zip
            ├── MyProject_20260814_123930.zip
            ├── MyProject_20260814_125100.zip
            ├── MyProject_20260814_125129.zip
            └── MyProject_20260814_130501.zip

---
 
 # Implementation

# Step 1: Backup Creation

The script reads the project directory:

/home/ubuntu/github-project

and creates a timestamped ZIP file:

MyProject_20260814_130501.zip

The backup is stored in:

~/backups/MyProject/2026/08/14/

---

# Step 2: Google Drive Upload

The generated ZIP file is uploaded using rclone:

rclone copy backup.zip gdrive:BackupFolder

The script checks whether the upload is successful and records the result in the log.

---

# Step 3: Backup Rotation

The script applies configurable retention policies:

DAILY_RETENTION=7
WEEKLY_RETENTION=4
MONTHLY_RETENTION=3

The rotation process:

Retains the latest daily backups.
Retains selected weekly backups, such as Sunday backups.
Retains monthly backups.
Deletes backups that exceed the configured retention limits.

---

# Step 4: Logging

The backup process is recorded in:

~/backups/MyProject/backup.log

Example:

2026-08-14 13:05:01 - Starting backup
2026-08-14 13:05:01 - Project: MyProject
2026-08-14 13:05:01 - Backup file: MyProject_20260814_130501.zip
2026-08-14 13:05:01 - ZIP archive created successfully
2026-08-14 13:05:03 - Google Drive upload successful
2026-08-14 13:05:03 - Backup rotation completed
2026-08-14 13:05:04 - Notification sent successfully
2026-08-14 13:05:04 - Backup completed successfully

---

# Step 5: Webhook Notification

After a successful backup, the script sends a POST request using cURL:

curl -X POST \
-H "Content-Type: application/json" \
-d '{"project":"MyProject","date":"2026-08-14 13:05:04","test":"BackupSuccessful"}' \
https://webhook.site/your-unique-url

The notification can be disabled using:

./backup_script.sh --no-notify

---

# Step 6: Automated Scheduling

Cron automatically executes the script according to the configured schedule.

The successful Cron execution was verified using:

cat ~/backups/MyProject/cron.log
Results

The project was successfully implemented and tested.

A timestamped ZIP backup was successfully created:

MyProject_20260814_130501.zip

The backup was stored locally in the required structure:

/home/ubuntu/backups/MyProject/2026/08/14/

The backup was successfully uploaded to:

gdrive:BackupFolder

The log confirmed:

- ZIP archive created successfully
- Google Drive upload successful
- Backup rotation completed
- Notification sent successfully
- Backup completed successfully

Cron automation was also successfully tested, confirming that the backup script can execute automatically according to the configured schedule.

---

# Conclusion

The Automated Backup and Rotation Script with Google Drive Integration project was successfully implemented and tested as an automated backup solution for important project files.

The Bash script successfully creates timestamped ZIP backups, stores them in a structured date-based directory, and uploads them to Google Drive using rclone. A configurable daily, weekly, and monthly rotation policy helps manage storage by removing older backups according to the defined retention settings.

The project also includes backup logging and a cURL webhook notification that reports successful backup completion. Cron was configured to automate the backup process at scheduled intervals, eliminating the need for manual execution.

The successful test confirmed that the backup was created, uploaded to Google Drive, logged correctly, rotation was executed, and the notification was sent successfully. Overall, the project demonstrates practical Linux automation, Bash scripting, cloud backup, scheduling, backup management, and DevOps concepts.
