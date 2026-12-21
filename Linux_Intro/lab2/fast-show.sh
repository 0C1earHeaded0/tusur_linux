#!/bin/bash

# Отображает всю необходимую информацию о сервере

UNDERLINED='\033[4m'
BOLD='\033[1m'
RED='\033[0;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGNETA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'
NC='\033[0m' # No Color (Reset)

OUT_FILENAME="report.txt"

output="
${UNDERLINED}$(date)${NC}

${YELLOW}Host:${NC} $(uname -n)
${YELLOW}IPs:${NC}
$(ip a | grep -E "^\s*inet\s+")

Uptime: ${GREEN}$(uptime | awk -F, '{print $1}' | xargs)${NC}
Load Avarage: ${CYAN}$(cat /proc/loadavg | cut -d' ' -f1-3)${NC}
OS Version: ${GREEN}$(cat /etc/os-release | grep -i '^pretty.*=' | awk -F'=' '{print $2}')${NC}
Kernel Version: ${GREEN}$(uname -r)${NC}
Registered users: ${GREEN}$(users)${NC}

${YELLOW}Memory:${NC}
`free -b | awk 'NR == 2 {\
    print "Total: " $2/1024/1024/1024 " Gb"; \
    print "Used: " $3/1024/1024/1024 " Gb (" $3/$2*100 "%)"; \
    print "Free: " $4/1024/1024/1024 " Gb (" $4/$2*100 "%)"; \
    print "Available: " $7/1024/1024/1024 " Gb (" $7/$2*100 "%)" \
}'`

${YELLOW}CPU:${NC}
$(cat /proc/cpuinfo | grep "model name" | uniq)
$(cat /proc/cpuinfo | grep "cpu cores" | uniq)

${YELLOW}Disk usage:${NC}
$(df -hx tmpfs -x devtmpfs)

${YELLOW}TOP10 by memory cons:${NC}
$(ps -eo pid,%mem,rss,comm --sort=-%mem | head -10 | numfmt --header --field=3 --to=iec --from-unit=Ki)

${YELLOW}TOP10 by CPU cons:${NC}
$(ps -eo pid,%cpu,time,comm --sort=-%cpu | head -10)
"
echo -e "$output" | tee "${OUT_FILENAME}"
