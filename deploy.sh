#!/bin/bash

# n8n Deployment Script
# Reads n8n-deployment.yaml and deploys with appropriate configuration

set -e  # Exit on any error

echo "🚀 n8n Deployment Script"
echo "========================="

# Check if configuration file exists
if [ ! -f "n8n-deployment.yaml" ]; then
    echo "❌ Configuration file 'n8n-deployment.yaml' not found!"
    exit 1
fi

# Function to extract YAML values (simple parsing)
get_yaml_value() {
    local key=$1
    local file=$2
    grep "^${key}:" "$file" | cut -d: -f2 | tr -d ' ' | tr -d '"'
}

# Function to extract YAML array (simple parsing)
get_yaml_array() {
    local key=$1
    local file=$2
    local start_line=$(grep -n "^  ${key}:" "$file" | cut -d: -f1)
    if [ -n "$start_line" ]; then
        # Extract array values (simple approach)
        # Stop at the next section (line starting with 2 spaces + letter)
        sed -n "${start_line},/^  [a-zA-Z]/p" "$file" | grep "^[[:space:]]*-" | sed 's/^[[:space:]]*-[[:space:]]*//' | tr -d '"' | tr '\n' ',' | sed 's/,$//'
    fi
}

# Read configuration
echo "📋 Reading configuration from n8n-deployment.yaml..."

MODE=$(get_yaml_value "mode" "n8n-deployment.yaml")
COMMUNITY_ENABLED=$(get_yaml_value "packagesEnabled" "n8n-deployment.yaml")

echo "   Mode: $MODE"
echo "   Community packages enabled: $COMMUNITY_ENABLED"

# Set environment variables based on mode
if [ "$MODE" = "whitelist" ]; then
    echo "✅ Whitelist mode selected"
    nodes_list=$(get_yaml_array "whitelist" "n8n-deployment.yaml")
    # Convert to JSON array format
    NODES_INCLUDE='['$(echo "$nodes_list" | tr ',' '\n' | sed 's/^/"/;s/$/"/' | tr '\n' ',' | sed 's/,$//')']'
    NODES_EXCLUDE=""
    echo "   Nodes to include: $NODES_INCLUDE"
elif [ "$MODE" = "blacklist" ]; then
    echo "✅ Blacklist mode selected"
    nodes_list=$(get_yaml_array "blacklist" "n8n-deployment.yaml")
    # Convert to JSON array format
    NODES_EXCLUDE='['$(echo "$nodes_list" | tr ',' '\n' | sed 's/^/"/;s/$/"/' | tr '\n' ',' | sed 's/,$//')']'
    NODES_INCLUDE=""
    echo "   Nodes to exclude: $NODES_EXCLUDE"
else
    echo "❌ Invalid mode: $MODE. Must be 'whitelist' or 'blacklist'"
    exit 1
fi

# Set environment variables for Docker Compose
export N8N_COMMUNITY_PACKAGES_ENABLED=${COMMUNITY_ENABLED:-false}

# Export only the relevant variable based on mode
if [ "$MODE" = "whitelist" ]; then
    export NODES_INCLUDE
    # Set NODES_EXCLUDE to empty to override docker-compose default
    export NODES_EXCLUDE=""
elif [ "$MODE" = "blacklist" ]; then
    export NODES_EXCLUDE
    # Set NODES_INCLUDE to empty to override docker-compose default
    export NODES_INCLUDE=""
fi

echo ""
echo "🔧 Environment variables set:"
echo "   N8N_COMMUNITY_PACKAGES_ENABLED=$N8N_COMMUNITY_PACKAGES_ENABLED"
echo "   NODES_INCLUDE=$NODES_INCLUDE"
echo "   NODES_EXCLUDE=$NODES_EXCLUDE"
echo ""

# Deploy with Docker Compose
echo "🐳 Deploying with Docker Compose..."
docker-compose up -d

echo ""
echo "🎉 Deployment complete!"
echo "💡 Check status with: docker-compose ps"
echo "📊 View logs with: docker-compose logs n8n"
echo "🌐 Access n8n at: http://localhost:5678"
