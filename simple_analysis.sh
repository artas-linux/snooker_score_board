#!/bin/bash

# Simple Snooker Score Board Analysis Script

echo "🎯 Snooker Score Board Analysis Script"

# Check if required tools are available
command -v flutter >/dev/null 2>&1 || { echo >&2 "❌ Flutter is not installed or not in PATH"; exit 1; }
command -v google-chrome-stable >/dev/null 2>&1 || { echo >&2 "❌ Google Chrome is not installed"; exit 1; }

# Define ports
FLUTTER_PORT=8080
CHROME_DEBUG_PORT=9225
SESSION_DIR="/tmp/snooker_analysis_$(date +%s)"

# Cleanup function
cleanup() {
    echo "🧹 Cleaning up..."
    pkill -f "flutter run.*${FLUTTER_PORT}" 2>/dev/null || true
    pkill -f "google-chrome.*${CHROME_DEBUG_PORT}" 2>/dev/null || true
    rm -rf "${SESSION_DIR}"
}

# Set trap for cleanup
trap cleanup EXIT INT TERM

# Kill any existing processes on our ports
echo "🛑 Stopping any existing analysis processes..."
pkill -f "flutter run.*${FLUTTER_PORT}" 2>/dev/null || true
pkill -f "google-chrome.*${CHROME_DEBUG_PORT}" 2>/dev/null || true

# Create session directory
mkdir -p "${SESSION_DIR}"

echo "🚀 Starting analysis workflow..."

# Step 1: Start Flutter web server
echo "1️⃣ Starting Flutter web server..."
flutter run -d web-server --web-port ${FLUTTER_PORT} --web-hostname 127.0.0.1 > /tmp/flutter_analysis.log 2>&1 &
FLUTTER_PID=$!

# Give it time to start
sleep 8

# Verify server is running
if ! curl -s http://localhost:${FLUTTER_PORT}/ >/dev/null; then
    echo "❌ Failed to start Flutter server"
    echo "--- Server log ---"
    cat /tmp/flutter_analysis.log
    exit 1
fi

echo "✅ Flutter server running on http://localhost:${FLUTTER_PORT}/"

# Step 2: Start Chrome with remote debugging
echo "2️⃣ Starting Chrome with remote debugging..."
google-chrome-stable \
    --headless=new \
    --remote-debugging-port=${CHROME_DEBUG_PORT} \
    --no-sandbox \
    --disable-gpu \
    --disable-web-security \
    --user-data-dir="${SESSION_DIR}" \
    --disable-background-timer-throttling \
    --disable-renderer-backgrounding \
    --disable-backgrounding-occluded-windows \
    http://localhost:${FLUTTER_PORT}/ > /tmp/chrome_analysis.log 2>&1 &

CHROME_PID=$!

# Wait for Chrome to start
sleep 5

# Verify Chrome DevTools is available
if ! curl -s http://localhost:${CHROME_DEBUG_PORT}/json/version >/dev/null; then
    echo "❌ Failed to start Chrome with remote debugging"
    echo "--- Chrome log ---"
    cat /tmp/chrome_analysis.log
    exit 1
fi

echo "✅ Chrome DevTools available at http://localhost:${CHROME_DEBUG_PORT}/"

# Step 3: Basic connectivity check
echo "3️⃣ Checking basic connectivity..."
if curl -s http://localhost:${FLUTTER_PORT}/ | grep -q "Snooker Score Board"; then
    echo "✅ Application is accessible and responding correctly"
else
    echo "⚠️  Application response doesn't contain expected content"
fi

# Step 4: Check available DevTools targets
echo "4️⃣ Available DevTools targets:"
curl -s http://localhost:${CHROME_DEBUG_PORT}/json/list | python3 -m json.tool || echo "❌ Failed to get DevTools targets"

echo ""
echo "✅ Analysis setup complete!"
echo ""
echo "🔧 Manual testing endpoints:"
echo "   Flutter App: http://localhost:${FLUTTER_PORT}/"
echo "   Chrome DevTools: http://localhost:${CHROME_DEBUG_PORT}/"
echo ""
echo "📝 Next steps:"
echo "   1. Connect to Chrome DevTools for performance analysis"
echo "   2. Use Playwright/MCP tools for programmatic testing"
echo "   3. Run performance traces using DevTools Protocol"
echo ""
echo "⏹️  Press Ctrl+C to stop all processes"

# Wait indefinitely
wait $FLUTTER_PID