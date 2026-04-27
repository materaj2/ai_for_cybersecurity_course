#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}AI for Cybersecurity Lab Teardown${NC}"
echo -e "${BLUE}======================================${NC}\n"

echo -e "${YELLOW}[*] This will stop and remove all containers and volumes${NC}"
read -p "Are you sure you want to continue? (yes/no): " -r
echo
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo -e "${YELLOW}[*] Teardown cancelled${NC}"
    exit 0
fi

echo -e "${YELLOW}[*] Stopping services...${NC}"
docker-compose down -v
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[+] Services stopped and removed${NC}"
else
    echo -e "${RED}[!] Failed to stop services${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[*] Removing orphaned containers...${NC}"
docker container prune -f 2>/dev/null

echo -e "\n${BLUE}======================================${NC}"
echo -e "${GREEN}[+] Lab environment has been completely removed${NC}"
echo -e "${BLUE}======================================${NC}\n"

echo -e "${YELLOW}To restart the lab, run:${NC}"
echo -e "  ${BLUE}./setup.sh${NC}\n"
