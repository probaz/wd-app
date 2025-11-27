#!/bin/bash

# Women's Den Mobile App - Configuration Script
# This script helps you configure the mobile app for local development

echo "================================================"
echo "  Women's Den Mobile App - Configuration"
echo "================================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get local IP address
echo "🔍 Detecting your local IP address..."
echo ""

if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    LOCAL_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -n 1)
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    LOCAL_IP=$(hostname -I | awk '{print $1}')
else
    # Windows (Git Bash)
    LOCAL_IP=$(ipconfig | grep "IPv4" | awk '{print $NF}' | head -n 1)
fi

if [ -z "$LOCAL_IP" ]; then
    echo -e "${RED}❌ Could not detect IP address automatically${NC}"
    echo "Please enter your local IP address manually:"
    read -p "IP Address: " LOCAL_IP
else
    echo -e "${GREEN}✅ Detected IP: $LOCAL_IP${NC}"
    echo ""
    read -p "Is this correct? (y/n): " CONFIRM

    if [[ $CONFIRM != "y" && $CONFIRM != "Y" ]]; then
        echo "Please enter your local IP address:"
        read -p "IP Address: " LOCAL_IP
    fi
fi

echo ""
echo "================================================"
echo "  Configuration Summary"
echo "================================================"
echo ""
echo "API Base URL: http://$LOCAL_IP:5000/api/v1"
echo "Socket URL:   http://$LOCAL_IP:5000"
echo ""

# Update env_config.dart
CONFIG_FILE="lib/config/env_config.dart"

if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ Configuration file not found: $CONFIG_FILE${NC}"
    exit 1
fi

echo "📝 Updating configuration file..."

# Backup original file
cp "$CONFIG_FILE" "$CONFIG_FILE.backup"

# Update the default values in env_config.dart
sed -i.tmp "s|defaultValue: 'http://localhost:5000/api/v1'|defaultValue: 'http://$LOCAL_IP:5000/api/v1'|g" "$CONFIG_FILE"
sed -i.tmp "s|defaultValue: 'http://localhost:5000'|defaultValue: 'http://$LOCAL_IP:5000'|g" "$CONFIG_FILE"

# Clean up temporary files
rm -f "$CONFIG_FILE.tmp"

echo -e "${GREEN}✅ Configuration updated successfully!${NC}"
echo ""
echo "================================================"
echo "  Next Steps"
echo "================================================"
echo ""
echo "1. Make sure the backend server is running:"
echo "   ${YELLOW}cd ../womens-den-software && npm start${NC}"
echo ""
echo "2. Install dependencies (if not already done):"
echo "   ${YELLOW}flutter pub get${NC}"
echo ""
echo "3. Run the app:"
echo "   ${YELLOW}flutter run${NC}"
echo ""
echo "4. Test the connection:"
echo "   - The app should connect to: http://$LOCAL_IP:5000"
echo "   - Chat should work in real-time"
echo "   - All features should be functional"
echo ""
echo "💡 Tip: If you change networks, run this script again!"
echo ""
echo "================================================"
echo ""

# Ask if user wants to run flutter pub get
read -p "Would you like to run 'flutter pub get' now? (y/n): " RUN_PUB_GET

if [[ $RUN_PUB_GET == "y" || $RUN_PUB_GET == "Y" ]]; then
    echo ""
    echo "📦 Installing dependencies..."
    flutter pub get

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Dependencies installed successfully!${NC}"
        echo ""
        echo "🚀 You're all set! Run 'flutter run' to start the app."
    else
        echo -e "${RED}❌ Failed to install dependencies${NC}"
        echo "Please run 'flutter pub get' manually."
    fi
fi

echo ""
echo "Done! 🎉"
echo ""
