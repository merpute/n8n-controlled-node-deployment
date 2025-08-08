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

# Test 4: Check container logs for errors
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
