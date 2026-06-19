#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting selected services deployment...${NC}"

# Step 1: Create Docker network
echo -e "${YELLOW}Step 1: Creating Docker network...${NC}"
docker network rm mesx-net 2>/dev/null
./create-docker-network.sh

# List of services to start
SELECTED_SERVICES=("consul" "kong" "nats" "rabbitmq" "local_db")

# Step 2: Start each selected service
echo -e "${YELLOW}Step 2: Starting services: ${SELECTED_SERVICES[*]}${NC}"

for SERVICE in "${SELECTED_SERVICES[@]}"; do
    if [ -d "$SERVICE" ]; then
        echo -e "${YELLOW}Starting services in $SERVICE...${NC}"
        cd "$SERVICE" || continue
        
        # Check for docker-compose file
        if [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
            docker compose up -d
            if [ $? -eq 0 ]; then
                echo -e "${GREEN}Successfully started $SERVICE${NC}"
            else
                echo -e "${YELLOW}Failed to start $SERVICE${NC}"
            fi
        else
            echo -e "${YELLOW}No docker-compose file found in $SERVICE${NC}"
        fi
        
        cd - > /dev/null
    else
        echo -e "${YELLOW}Directory $SERVICE not found!${NC}"
    fi
done

echo -e "${GREEN}Selected services have been deployed!${NC}"
echo -e "${YELLOW}Check running containers with: docker ps${NC}"
