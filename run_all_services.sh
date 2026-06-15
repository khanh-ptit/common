#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting deployment script...${NC}"

# Step 1: Run the create-docker-network.sh script to create the network
echo -e "${YELLOW}Step 1: Creating Docker network using create-docker-network.sh${NC}"
docker network rm mesx-net
./create-docker-network.sh

# Check if the network creation was successful
if [ $? -ne 0 ]; then
    echo -e "${YELLOW}Failed to create Docker network. Exiting.${NC}"
    exit 1
fi

# Step 2: Find docker-compose files only in immediate child directories
echo -e "${YELLOW}Step 2: Searching for docker-compose files in immediate child directories...${NC}"
COMPOSE_FILES=$(find ./* -maxdepth 0 -type d | while read dir; do
    find "$dir" -maxdepth 1 -name "docker-compose.yml" -o -name "docker-compose.yaml"
done)

# Also check for docker-compose files in the current directory
CURRENT_DIR_COMPOSE=$(find . -maxdepth 1 -name "docker-compose.yml" -o -name "docker-compose.yaml")
if [ -n "$CURRENT_DIR_COMPOSE" ]; then
    COMPOSE_FILES="$COMPOSE_FILES
$CURRENT_DIR_COMPOSE"
fi

if [ -z "$COMPOSE_FILES" ]; then
    echo -e "${YELLOW}No docker-compose files found${NC}"
    exit 1
fi

# Count the number of compose files found
FILE_COUNT=$(echo "$COMPOSE_FILES" | wc -l)
echo -e "${GREEN}Found $FILE_COUNT docker-compose file(s)${NC}"

# Step 3: Run docker compose up for each file
echo -e "${YELLOW}Step 3: Starting services in each folder${NC}"
for COMPOSE_FILE in $COMPOSE_FILES; do
    DIR=$(dirname "$COMPOSE_FILE")
    FILE=$(basename "$COMPOSE_FILE")

    echo -e "${YELLOW}Starting services in $DIR${NC}"

    # Navigate to the directory and run docker compose
    cd "$DIR" || continue

    # Try with docker compose (new format) first, fall back to docker-compose if needed
    if command -v docker &>/dev/null && docker compose version &>/dev/null; then
        docker compose -f "$FILE" up -d
    elif command -v docker-compose &>/dev/null; then
        docker-compose -f "$FILE" up -d
    else
        echo -e "${YELLOW}Neither docker compose nor docker-compose commands are available in $DIR${NC}"
        echo -e "${YELLOW}Please install Docker Compose to continue${NC}"
        cd - > /dev/null
        continue
    fi

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}Successfully started services in $DIR${NC}"
    else
        echo -e "${YELLOW}Failed to start services in $DIR${NC}"
    fi

    # Return to the original directory
    cd - > /dev/null
done

echo -e "${GREEN}All Docker services have been deployed!${NC}"
echo -e "${YELLOW}To check running containers, use: docker ps${NC}"
