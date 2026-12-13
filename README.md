# Network Troubleshooting Toolkit (Bash)

A modular, menu-driven Linux network diagnostics and auditing CLI toolkit built in Bash for Ubuntu systems. It automates connectivity verification, DNS lookups, interface/routing inspection, port testing, firewall auditing, timestamped activity logging, and full diagnostic report generation.

## Project Structure

```text
Network-Troubleshooting-Toolkit/
├── scripts/          # Core interactive Bash diagnostic script
├── reports/          # Auto-generated full diagnostic reports (.txt)
├── logs/             # Timestamped execution & error activity logs
├── documentation/    # Detailed usage and troubleshooting guide
├── screenshots/      # Verified execution screenshots from Ubuntu VM
└── README.md         # Project overview and quickstart
```

## Features

- **Interactive CLI Menu:** 9 diagnostic and logging modules with input validation.
- **Automated Reporting:** Generates timestamped system network snapshots (`IP`, `Routes`, `DNS`, `Ping`, `Listening Ports`, `Firewall`) inside `reports/`.
- **Persistent Activity Logging:** Records every test result (`PASS` / `ERROR` / audit trail) in `logs/`.
- **Error Handling:** Validates port numbers, host inputs, and command execution states.

## Quick Start

1. **Install dependencies (Ubuntu/Debian):**
   ```bash
   sudo apt update && sudo apt install -y git curl iputils-ping traceroute dnsutils net-tools iproute2 netcat-openbsd ufw
   ```

2. **Make the script executable and run:**
   ```bash
   chmod +x scripts/*.sh
   ./scripts/$(ls scripts/ | head -n 1)
   ```

## Sample Output

- **Full Diagnostic Report:** `reports/diagnostic_report_YYYY-MM-DD_HH-MM-SS.txt`
- **Detailed Guide:** See [`documentation/USAGE.md`](documentation/USAGE.md)
- **Execution Screenshots:** Available in [`screenshots/`](screenshots/)
