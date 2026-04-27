#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}AI for Cybersecurity Lab Setup${NC}"
echo -e "${BLUE}======================================${NC}\n"

# Check if Docker is installed
echo -e "${YELLOW}[*] Checking Docker installation...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}[!] Docker is not installed. Please install Docker first.${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Docker found: $(docker --version)${NC}"

# Check if Docker Compose is installed
echo -e "${YELLOW}[*] Checking Docker Compose installation...${NC}"
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}[!] Docker Compose is not installed. Please install Docker Compose first.${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Docker Compose found: $(docker-compose --version)${NC}"

# Check available RAM (minimum 8GB)
echo -e "${YELLOW}[*] Checking system memory...${NC}"
MEMORY_GB=$(free -g | awk '/^Mem:/{print $2}')
if [ "$MEMORY_GB" -lt 8 ]; then
    echo -e "${RED}[!] Warning: System has ${MEMORY_GB}GB RAM. 8GB minimum recommended.${NC}"
else
    echo -e "${GREEN}[+] System memory: ${MEMORY_GB}GB${NC}"
fi

# Check available disk space (minimum 20GB)
echo -e "${YELLOW}[*] Checking disk space...${NC}"
DISK_GB=$(df / | awk 'NR==2 {printf "%.0f\n", $4/1024/1024}')
if [ "$DISK_GB" -lt 20 ]; then
    echo -e "${RED}[!] Warning: Available disk space is ${DISK_GB}GB. 20GB minimum recommended.${NC}"
else
    echo -e "${GREEN}[+] Available disk space: ${DISK_GB}GB${NC}"
fi

# Check Docker daemon
echo -e "${YELLOW}[*] Checking Docker daemon...${NC}"
if ! docker ps &> /dev/null; then
    echo -e "${RED}[!] Docker daemon is not running. Please start Docker.${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Docker daemon is running${NC}"

# Create required directories
echo -e "\n${YELLOW}[*] Creating directories...${NC}"
mkdir -p notebooks sample_data logs
echo -e "${GREEN}[+] Directories created${NC}"

# Pull images
echo -e "\n${YELLOW}[*] Pulling Docker images (this may take a few minutes)...${NC}"
docker-compose pull
if [ $? -ne 0 ]; then
    echo -e "${RED}[!] Failed to pull images${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Images pulled successfully${NC}"

# Start services
echo -e "\n${YELLOW}[*] Starting services...${NC}"
docker-compose up -d
if [ $? -ne 0 ]; then
    echo -e "${RED}[!] Failed to start services${NC}"
    exit 1
fi
echo -e "${GREEN}[+] Services started${NC}"

# Wait for services to be healthy
echo -e "\n${YELLOW}[*] Waiting for services to be healthy...${NC}"
SERVICES=("elasticsearch-server" "kibana-server" "dvwa-server" "jupyter-server")
TIMEOUT=300
ELAPSED=0

for service in "${SERVICES[@]}"; do
    echo -e "${YELLOW}[*] Checking $service...${NC}"
    while [ $ELAPSED -lt $TIMEOUT ]; do
        if docker ps | grep -q "$service"; then
            HEALTH=$(docker inspect --format='{{.State.Health.Status}}' "$service" 2>/dev/null)
            if [ "$HEALTH" == "healthy" ] || [ -z "$HEALTH" ]; then
                echo -e "${GREEN}[+] $service is ready${NC}"
                break
            fi
        fi
        sleep 5
        ELAPSED=$((ELAPSED + 5))
    done
done

# Get Jupyter token
echo -e "\n${YELLOW}[*] Retrieving Jupyter token...${NC}"
JUPYTER_TOKEN=$(docker logs jupyter-server 2>/dev/null | grep "token=" | tail -1 | sed 's/.*token=\([a-f0-9]*\).*/\1/')

# Display service URLs and credentials
echo -e "\n${BLUE}======================================${NC}"
echo -e "${BLUE}Lab Environment Ready!${NC}"
echo -e "${BLUE}======================================${NC}\n"

echo -e "${GREEN}[+] Service URLs:${NC}"
echo -e "  Jupyter Notebook: ${BLUE}http://localhost:8888${NC}"
if [ -n "$JUPYTER_TOKEN" ]; then
    echo -e "  Token: ${BLUE}${JUPYTER_TOKEN}${NC}"
fi
echo -e "  Elasticsearch: ${BLUE}http://localhost:9200${NC}"
echo -e "  Kibana: ${BLUE}http://localhost:5601${NC}"
echo -e "  DVWA: ${BLUE}http://localhost:8080${NC}"
echo -e "    Default credentials: admin / password\n"

echo -e "${GREEN}[+] Access Kali Linux:${NC}"
echo -e "  ${BLUE}docker exec -it kali-linux bash${NC}\n"

echo -e "${GREEN}[+] View logs:${NC}"
echo -e "  ${BLUE}docker-compose logs -f [service_name]${NC}\n"

echo -e "${GREEN}[+] To stop all services:${NC}"
echo -e "  ${BLUE}./teardown.sh${NC}\n"

echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}Next Steps:${NC}"
echo -e "${BLUE}======================================${NC}"
echo -e "1. Open Jupyter at http://localhost:8888"
echo -e "2. Navigate to the notebooks directory"
echo -e "3. Start with Lab1_Environment_Setup.ipynb"
echo -e "4. Follow the labs in order (Lab1 through Lab8)"
echo -e "5. Check troubleshooting guide in README.md if issues arise\n"
