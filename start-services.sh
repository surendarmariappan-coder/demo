#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}========================================${NC}"
echo -e "${YELLOW}Spring Cloud Multi-Module Startup${NC}"
echo -e "${YELLOW}========================================${NC}"

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

if ! command -v java &> /dev/null; then
    echo -e "${RED}Java is not installed${NC}"
    exit 1
fi

if ! command -v git &> /dev/null; then
    echo -e "${RED}Git is not installed${NC}"
    exit 1
fi

JAVA_VERSION=$(java -version 2>&1 | grep -oP 'version "\K[^"]+')
echo -e "${GREEN}✓ Java $JAVA_VERSION found${NC}"

# Build the project
echo -e "\n${YELLOW}Building the project...${NC}"
./gradlew clean build -x test

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Build successful${NC}"

# Check if config repo exists
if [ ! -d ~/config-repo ]; then
    echo -e "\n${YELLOW}Config repository not found. Initializing...${NC}"
    ./setup-config-repo.sh
fi

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}All prerequisites met!${NC}"
echo -e "${GREEN}========================================${NC}"

echo -e "\n${YELLOW}To start the applications, open three terminals and run:${NC}"
echo -e "\n${GREEN}Terminal 1 - Config Server (port 8888):${NC}"
echo -e "  ./gradlew :config-server:bootRun"

echo -e "\n${GREEN}Terminal 2 - Sample Application (port 9090):${NC}"
echo -e "  ./gradlew :sample-app:bootRun"

echo -e "\n${GREEN}Terminal 3 - Gateway (port 8080):${NC}"
echo -e "  ./gradlew :gateway:bootRun"

echo -e "\n${YELLOW}Wait until all services are started before testing.${NC}"
echo -e "\n${YELLOW}To test the setup:${NC}"
echo -e "  curl http://localhost:9090/api/hello  # Direct access to sample app"
echo -e "  curl http://localhost:8080/api/hello  # Access through gateway"

