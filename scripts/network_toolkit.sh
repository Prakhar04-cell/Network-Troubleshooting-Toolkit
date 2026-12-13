
#!/bin/bash

# Network Troubleshooting Toolkit
# Linux Administration Project

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$BASE_DIR/logs"
REPORT_DIR="$BASE_DIR/reports"

mkdir -p "$LOG_DIR" "$REPORT_DIR"

TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
LOG_FILE="$LOG_DIR/network_toolkit.log"
REPORT_FILE="$REPORT_DIR/diagnostic_report_$TIMESTAMP.txt"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo "[$(date '+%F %T')] $*" | tee -a "$LOG_FILE"
}

header() {
    clear
    echo "=========================================="
    echo "      NETWORK TROUBLESHOOTING TOOLKIT"
    echo "=========================================="
}

check_command() {
    command -v "$1" >/dev/null 2>&1
}

connectivity_test() {
    echo -e "\n${BLUE}--- Internet Connectivity Test ---${NC}"
    read -rp "Enter hostname or IP [google.com]: " target
    target=${target:-google.com}

    if ping -c 3 -W 2 "$target"; then
        log "PASS: Connectivity test successful for $target"
    else
        log "FAIL: Connectivity test failed for $target"
        echo -e "${YELLOW}Check network connection, gateway and DNS.${NC}"
    fi
}

dns_test() {
    echo -e "\n${BLUE}--- DNS Resolution Test ---${NC}"
    read -rp "Enter domain [google.com]: " domain
    domain=${domain:-google.com}

    if check_command dig; then
        dig +time=3 +tries=1 "$domain"
        log "DNS lookup executed for $domain using dig"
    elif check_command nslookup; then
        nslookup "$domain"
        log "DNS lookup executed for $domain using nslookup"
    else
        echo -e "${RED}Neither dig nor nslookup is installed.${NC}"
        log "ERROR: DNS tools unavailable"
    fi
}

ip_configuration() {
    echo -e "\n${BLUE}--- IP Configuration ---${NC}"
    ip addr
    log "IP configuration inspected"
}

routing_table() {
    echo -e "\n${BLUE}--- Routing Table ---${NC}"
    ip route
    log "Routing table inspected"
}

traceroute_test() {
    echo -e "\n${BLUE}--- Traceroute Test ---${NC}"
    read -rp "Enter destination [google.com]: " target
    target=${target:-google.com}

    if check_command traceroute; then
        traceroute -m 12 -w 2 "$target"
        log "Traceroute executed for $target"
    else
        echo -e "${RED}Traceroute is not installed.${NC}"
        log "ERROR: Traceroute command unavailable"
    fi
}

port_check() {
    echo -e "\n${BLUE}--- Port Availability Test ---${NC}"
    read -rp "Enter host: " host
    read -rp "Enter port: " port

    if [[ ! "$port" =~ ^[0-9]+$ ]] || (( port < 1 || port > 65535 )); then
        echo -e "${RED}Invalid port number.${NC}"
        log "ERROR: Invalid port entered"
        return
    fi

    if ! check_command nc; then
        echo -e "${RED}Netcat is not installed.${NC}"
        return
    fi

    if nc -z -w 3 "$host" "$port"; then
        echo -e "${GREEN}Port $port is reachable on $host.${NC}"
        log "PASS: Port $port reachable on $host"
    else
        echo -e "${RED}Port $port is not reachable on $host.${NC}"
        log "FAIL: Port $port not reachable on $host"
    fi
}

firewall_check() {
    echo -e "\n${BLUE}--- Firewall Status ---${NC}"

    if check_command ufw; then
        sudo ufw status
        log "Firewall status inspected"
    else
        echo "UFW is not installed."
        log "ERROR: UFW unavailable"
    fi
}

full_diagnostics() {
    {
        echo "NETWORK TROUBLESHOOTING DIAGNOSTIC REPORT"
        echo "Generated: $(date)"
        echo "Hostname: $(hostname)"
        echo "=========================================="

        echo -e "\n--- IP Address ---"
        ip addr

        echo -e "\n--- Routing Table ---"
        ip route

        echo -e "\n--- DNS Configuration ---"
        if check_command resolvectl; then
            resolvectl status
        else
            cat /etc/resolv.conf
        fi

        echo -e "\n--- Internet Connectivity ---"
        ping -c 3 -W 2 1.1.1.1

        echo -e "\n--- DNS Test ---"
        getent hosts google.com

        echo -e "\n--- Listening Ports ---"
        ss -tuln

        echo -e "\n--- Firewall Status ---"
        sudo ufw status
    } 2>&1 | tee "$REPORT_FILE"

    log "Full diagnostic report generated: $REPORT_FILE"
    echo -e "\n${GREEN}Report saved: $REPORT_FILE${NC}"
}

view_logs() {
    echo -e "\n${BLUE}--- Recent Activity Logs ---${NC}"
    if [[ -s "$LOG_FILE" ]]; then
        tail -n 30 "$LOG_FILE"
    else
        echo "No logs available yet."
    fi
}

while true; do
    header
    echo "1. Internet Connectivity Test"
    echo "2. DNS Resolution Test"
    echo "3. IP Configuration"
    echo "4. Routing Table"
    echo "5. Traceroute"
    echo "6. Port Availability Test"
    echo "7. Firewall Status"
    echo "8. Full Network Diagnostics & Report"
    echo "9. View Activity Logs"
    echo "0. Exit"
    echo "------------------------------------------"

    read -rp "Select an option: " choice

    case "$choice" in
        1) connectivity_test ;;
        2) dns_test ;;
        3) ip_configuration ;;
        4) routing_table ;;
        5) traceroute_test ;;
        6) port_check ;;
        7) firewall_check ;;
        8) full_diagnostics ;;
        9) view_logs ;;
        0) echo "Exiting Network Troubleshooting Toolkit."; exit 0 ;;
        *) echo -e "${RED}Invalid option. Try again.${NC}" ;;
    esac

    echo
    read -rp "Press Enter to return to menu..."
done



