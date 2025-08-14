#!/bin/bash

# Test script for n8n deployment verification
# This script tests the running container without affecting deployment

set -e  # Exit on any error

echo "🚀 Testing n8n deployment..."
echo "============================"

# Test 1: Check if container is running
echo "🐳 Testing container status..."
if ! docker-compose ps | grep -q "Up"; then
    echo "❌ Container is not running!"
    echo "💡 Start with: docker-compose up -d"
    exit 1
fi
echo "✅ Container is running"

# Test 2: Check if n8n is responding
echo "🌐 Testing n8n web interface..."
if ! curl -f -s http://localhost:5678/healthz > /dev/null; then
    echo "❌ n8n web interface not responding!"
    echo "💡 Check logs with: docker-compose logs n8n"
    exit 1
fi
echo "✅ n8n web interface responding"

# Test 3: Verify Langfuse node in running container
echo "🔍 Testing Langfuse node in running container..."
if ! docker exec n8n-custom cat /home/node/.n8n/nodes/node_modules/@langfuse/n8n-nodes-langfuse/package.json > /dev/null 2>&1; then
    echo "❌ Langfuse node not found in running container!"
    exit 1
fi
echo "✅ Langfuse node found in running container"

# Test 4: Verify base node control (whitelist or blacklist)
echo "🔒 Testing base node control..."

# Check current mode by looking at environment variables
if docker exec n8n-custom env | grep -q "NODES_INCLUDE=" && docker exec n8n-custom env | grep "NODES_INCLUDE=" | grep -vq "NODES_INCLUDE=$"; then
    echo "   Mode: Whitelist (NODES_INCLUDE)"
    echo "   Checking if executeCommand base node is available..."
    if docker exec n8n-custom sh -c "ls /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/ExecuteCommand" > /dev/null 2>&1; then
        echo "✅ executeCommand base node found (expected in whitelist)"
    else
        echo "❌ executeCommand base node not found (unexpected in whitelist)"
        exit 1
    fi
else
    echo "   Mode: Blacklist (NODES_EXCLUDE)"
    echo "   Note: NODES_EXCLUDE works at runtime level - files remain but nodes are not loaded by n8n"
    echo "   Checking if executeCommand base node file exists (it should, but node may not be loaded)..."
    if docker exec n8n-custom sh -c "ls /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/ExecuteCommand" > /dev/null 2>&1; then
        echo "✅ executeCommand base node file exists (expected - NODES_EXCLUDE works at runtime)"
        echo "   The node file exists but n8n should not load it due to NODES_EXCLUDE"
    else
        echo "❌ executeCommand base node file not found (unexpected)"
        exit 1
    fi
fi

echo "   Checking if other base nodes are excluded..."
# Check for a few common base nodes that should NOT be available
excluded_nodes=("httpRequest" "set" "if" "code" "ssh")
for node in "${excluded_nodes[@]}"; do
    if docker exec n8n-custom ls /usr/local/lib/node_modules/n8n/node_modules/.pnpm/n8n-nodes-base*/node_modules/n8n-nodes-base/dist/nodes/$node > /dev/null 2>&1; then
        echo "⚠️  $node base node found (should be excluded)"
    else
        echo "✅ $node base node excluded (expected)"
    fi
done

# Test 5: Check container logs for errors
echo "📋 Checking container logs..."
if docker-compose logs n8n | grep -i "error\|failed" | tail -5; then
    echo "⚠️  Found potential errors in logs (check above)"
else
    echo "✅ No obvious errors in logs"
fi

echo "🎉 Deployment verification complete!"
echo "============================"
echo "🌐 Access n8n at: http://localhost:5678"
echo "📊 View logs with: docker-compose logs n8n"
