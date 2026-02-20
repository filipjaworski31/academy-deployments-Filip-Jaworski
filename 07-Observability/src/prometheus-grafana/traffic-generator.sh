#!/bin/bash

# Kolory
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}=========================================="
echo "TRAFFIC GENERATOR - Example App"
echo "==========================================${NC}"
echo ""

# URL aplikacji
APP_URL="http://localhost:8080"

# Liczniki
SUCCESS_COUNT=0
ERROR_COUNT=0
ITERATION=0

# Funkcja wysyłająca request
send_request() {
    local path=$1
    local expected_code=$2
    
    response=$(curl -s -o /dev/null -w "%{http_code}" "$APP_URL$path")
    
    if [ "$response" = "$expected_code" ]; then
        ((SUCCESS_COUNT++))
        echo -e "${GREEN}✓${NC} $path -> $response"
    else
        ((ERROR_COUNT++))
        echo -e "${RED}✗${NC} $path -> $response (expected $expected_code)"
    fi
}

# Generating test traffic
echo "Generating test traffic..."
echo "Press Ctrl+C to stop"
echo ""

while true; do
    ((ITERATION++))
    
    # 80% requests to / (success - 200)
    if [ $((ITERATION % 5)) -ne 0 ]; then
        send_request "/" "200"
    else
        # 20% requests to /err (error - 404)
        send_request "/err" "404"
    fi
    
    # Display statistics every 10 requests
    if [ $((ITERATION % 10)) -eq 0 ]; then
        TOTAL=$((SUCCESS_COUNT + ERROR_COUNT))
        ERROR_RATE=$(awk "BEGIN {printf \"%.2f\", ($ERROR_COUNT/$TOTAL)*100}")
        echo ""
        echo -e "${YELLOW}Stats:${NC} Total: $TOTAL | Success: $SUCCESS_COUNT | Errors: $ERROR_COUNT | Error Rate: $ERROR_RATE%"
        echo ""
    fi
    
    # Delay between requests (100ms)
    sleep 0.1
done
