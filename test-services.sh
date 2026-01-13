#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Spring Cloud Services Test Suite${NC}"
echo -e "${BLUE}========================================${NC}"

# Test Config Server
echo -e "\n${YELLOW}1. Testing Config Server (port 8888)...${NC}"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8888/gateway/main/gateway.yml)
if [ "$RESPONSE" == "200" ]; then
    echo -e "${GREEN}✓ Config Server is responding${NC}"
    echo -e "   Gateway config: $(curl -s http://localhost:8888/gateway/main/gateway.yml | head -5)"
else
    echo -e "${RED}✗ Config Server not responding (HTTP $RESPONSE)${NC}"
fi

# Test Sample App
echo -e "\n${YELLOW}2. Testing Sample Application (port 9090)...${NC}"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:9090/api/hello)
if [ "$RESPONSE" == "200" ]; then
    echo -e "${GREEN}✓ Sample Application is responding${NC}"
    echo -e "   Response: $(curl -s http://localhost:9090/api/hello)${NC}"
else
    echo -e "${RED}✗ Sample Application not responding (HTTP $RESPONSE)${NC}"
fi

# Test Gateway
echo -e "\n${YELLOW}3. Testing Gateway (port 8080)...${NC}"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/actuator/gateway/routes)
if [ "$RESPONSE" == "200" ]; then
    echo -e "${GREEN}✓ Gateway is responding${NC}"
    echo -e "   Routes:"
    curl -s http://localhost:8080/actuator/gateway/routes | grep -o '"id":"[^"]*"' | head -3
else
    echo -e "${RED}✗ Gateway not responding (HTTP $RESPONSE)${NC}"
fi

# Test Gateway proxying to Sample App
echo -e "\n${YELLOW}4. Testing Gateway route to Sample App...${NC}"
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/hello)
if [ "$RESPONSE" == "200" ]; then
    echo -e "${GREEN}✓ Gateway is proxying to Sample App${NC}"
    echo -e "   Response: $(curl -s http://localhost:8080/api/hello)${NC}"
else
    echo -e "${RED}✗ Gateway not proxying correctly (HTTP $RESPONSE)${NC}"
fi

# Test other endpoints
echo -e "\n${YELLOW}5. Testing additional endpoints...${NC}"

echo -e "${BLUE}Sample App - Status:${NC}"
curl -s http://localhost:9090/api/status || echo "Not available"

echo -e "\n${BLUE}Sample App - Health:${NC}"
curl -s http://localhost:9090/api/health || echo "Not available"

echo -e "\n${BLUE}Gateway - Status (via proxy):${NC}"
curl -s http://localhost:8080/api/status || echo "Not available"

echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}Test Suite Complete${NC}"
echo -e "${BLUE}========================================${NC}"

