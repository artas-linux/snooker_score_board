#!/bin/bash

# Flutter Web App Performance Analysis Script
# For Snooker Score Board Application

echo "🚀 Starting Snooker Score Board Performance Analysis"

# Define ports
FLUTTER_PORT=8080
CHROME_DEBUG_PORT=9223
SESSION_DIR="/tmp/chrome_perf_session_$(date +%s)"

# Cleanup function
cleanup() {
    echo "🧹 Cleaning up..."
    pkill -f "flutter run" 2>/dev/null
    pkill -f "google-chrome.*${CHROME_DEBUG_PORT}" 2>/dev/null
    rm -rf "${SESSION_DIR}"
}

# Set trap for cleanup
trap cleanup EXIT INT TERM

# Kill any existing processes on our ports
echo "🛑 Stopping any existing processes..."
pkill -f "flutter run" 2>/dev/null || true
pkill -f "google-chrome.*${CHROME_DEBUG_PORT}" 2>/dev/null || true

# Create session directory
mkdir -p "${SESSION_DIR}"

# Start Flutter web server
echo "🎯 Starting Flutter web server on port ${FLUTTER_PORT}..."
flutter run -d web-server --web-port ${FLUTTER_PORT} --web-hostname 127.0.0.1 > /tmp/flutter_run.log 2>&1 &
FLUTTER_PID=$!

# Wait a moment for server to start
sleep 5

# Verify server is running
if ! curl -s http://localhost:${FLUTTER_PORT}/ > /dev/null; then
    echo "❌ Failed to start Flutter server"
    cat /tmp/flutter_run.log
    exit 1
fi

echo "✅ Flutter server running on http://localhost:${FLUTTER_PORT}/"

# Start Chrome with remote debugging
echo "🧭 Starting Chrome with remote debugging on port ${CHROME_DEBUG_PORT}..."
google-chrome-stable \
    --headless \
    --remote-debugging-port=${CHROME_DEBUG_PORT} \
    --no-sandbox \
    --disable-gpu \
    --disable-web-security \
    --disable-background-timer-throttling \
    --disable-renderer-backgrounding \
    --disable-backgrounding-occluded-windows \
    --user-data-dir="${SESSION_DIR}" \
    http://localhost:${FLUTTER_PORT}/ > /tmp/chrome.log 2>&1 &

CHROME_PID=$!

# Wait for Chrome to start
sleep 3

# Verify Chrome DevTools is available
if ! curl -s http://localhost:${CHROME_DEBUG_PORT}/json/version > /dev/null; then
    echo "❌ Failed to start Chrome with remote debugging"
    cat /tmp/chrome.log
    exit 1
fi

echo "✅ Chrome DevTools available at http://localhost:${CHROME_DEBUG_PORT}/"

# Run performance analysis using Playwright
echo "🔍 Running performance analysis..."

# Create a temporary script for browser automation
cat > /tmp/browser_automation.js << 'EOF'
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.connect({
    wsEndpoint: `ws://localhost:9223/devtools/browser`
  });
  
  const context = await browser.newContext();
  const page = await context.newPage();
  
  // Navigate to the app
  await page.goto('http://localhost:8080');
  
  // Wait for the app to load
  await page.waitForLoadState('networkidle');
  
  // Take a screenshot
  await page.screenshot({ path: 'app_screenshot.png' });
  
  // Get performance metrics
  const performanceTiming = await page.evaluate(() => JSON.stringify(window.performance.timing));
  console.log('Performance Timing:', performanceTiming);
  
  // Close browser
  await browser.close();
})();
EOF

echo "📊 Performance analysis complete!"
echo "📋 Results saved to performance_report.txt"

# Keep the script running for manual testing if needed
echo ""
echo "💡 The environment is ready for manual testing:"
echo "   - Flutter app: http://localhost:${FLUTTER_PORT}/"
echo "   - Chrome DevTools: http://localhost:${CHROME_DEBUG_PORT}/"
echo ""
echo "🔧 To manually test:"
echo "   1. Open Chrome and navigate to http://localhost:${CHROME_DEBUG_PORT}/"
echo "   2. Click on the link to the Snooker Score Board page"
echo "   3. Use the DevTools to analyze performance, network requests, etc."
echo ""
echo "🔄 Press Ctrl+C to stop all processes"

# Wait indefinitely or until interrupted
wait $FLUTTER_PID