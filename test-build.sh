#!/bin/bash

# Test script for n8n Docker build and node installation
# This script tests the build process without affecting deployment

set -e  # Exit on any error

echo "🧪 Testing n8n Docker build and node installation..."
echo "=================================================="

# Test 1: Docker build
echo "📦 Testing Docker build..."
docker build -t test-n8n-build . || {
    echo "❌ Docker build failed!"
    exit 1
}
echo "✅ Docker build successful"

# Test 2: Check if image was created
echo "📋 Testing image creation..."
if ! docker images | grep -q "test-n8n-build"; then
    echo "❌ Test image not found!"
    exit 1
fi
echo "✅ Test image created successfully"

# Note: Detailed node verification will be done in deployment test
echo "ℹ️  Detailed node verification will be done after deployment"

# Cleanup test image
echo "🧹 Cleaning up test image..."
docker rmi test-n8n-build || true

echo "🎉 All tests passed! Ready for deployment."
echo "=================================================="
