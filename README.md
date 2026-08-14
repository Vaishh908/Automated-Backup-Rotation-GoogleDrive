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

