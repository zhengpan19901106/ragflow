#!/bin/bash

# Configuration Management Script

echo "=== Configuration Management Script ==="

# Create directory structure
echo "Creating configuration directory structure..."
mkdir -p "$(dirname "$0")/../../../.vscode" 2>/dev/null

# Copy environment variable configuration
echo "\nCopying environment variable configuration..."
if [ ! -f "$(dirname "$0")/../../../.env" ]; then
    cp "$(dirname "$0")/../../env/.env.template" "$(dirname "$0")/../../../.env"
    echo "Created .env file, please modify configuration according to your environment"
else
    echo ".env file already exists, skipping copy"
fi

# Copy VS Code configuration
echo "\nCopying VS Code configuration..."
if [ ! -f "$(dirname "$0")/../../../.vscode/launch.json" ]; then
    cp "$(dirname "$0")/../../ide/vscode.template.json" "$(dirname "$0")/../../../.vscode/launch.json"
    echo "Created VS Code launch configuration"
else
    echo "VS Code launch configuration already exists, skipping copy"
fi

echo "\n=== Configuration setup completed ==="
echo "Please modify configuration items in .env file according to your actual environment"
