#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Update Gateway Routes${NC}"
echo -e "${YELLOW}========================================${NC}"

CONFIG_FILE="$HOME/config-repo/gateway.yml"

if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}Config file not found: $CONFIG_FILE${NC}"
    exit 1
fi

echo -e "${YELLOW}Current routes configuration:${NC}"
cat "$CONFIG_FILE"

echo -e "\n${YELLOW}Edit the file: $CONFIG_FILE${NC}"
read -p "Press Enter to open in editor (nano)..."

nano "$CONFIG_FILE"

if [ $? -eq 0 ]; then
    echo -e "\n${YELLOW}Committing changes to git...${NC}"
    cd "$HOME/config-repo"
    git add gateway.yml
    git commit -m "Update gateway routes configuration at $(date)"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Changes committed${NC}"

        echo -e "\n${YELLOW}Refreshing gateway...${NC}"
        RESPONSE=$(curl -s -X POST http://localhost:8080/actuator/refresh)

        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ Gateway refresh triggered${NC}"
            echo -e "${GREEN}$RESPONSE${NC}"
        else
            echo -e "${RED}Failed to refresh gateway${NC}"
            echo -e "${YELLOW}Make sure the gateway is running on port 8080${NC}"
        fi
    else
        echo -e "${RED}Failed to commit changes${NC}"
    fi
else
    echo -e "${RED}Edit cancelled${NC}"
fi

