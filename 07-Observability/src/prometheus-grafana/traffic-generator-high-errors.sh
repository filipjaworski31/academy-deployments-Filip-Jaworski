#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}HIGH ERROR RATE GENERATOR${NC}"
echo "Sending 70% errors!"
echo ""

ITERATION=0

while true; do
    ((ITERATION++))
    
    # 30% success, 70% errors
    if [ $((ITERATION % 10)) -lt 3 ]; then
        curl -s -o /dev/null "http://localhost:8080/"
        echo -e "${GREEN}✓${NC} /"
    else
        curl -s -o /dev/null "http://localhost:8080/err"
        echo -e "${RED}✗${NC} /err"
    fi
    
    sleep 0.1
done
