# Snooker Score Board Testing and Analysis Guide

## Overview

This guide documents the comprehensive testing and analysis workflow for the Snooker Score Board Flutter web application. The workflow includes automated setup scripts, browser automation, performance analysis, and debugging techniques.

## Prerequisites

Before running the analysis, ensure you have:
1. Flutter SDK installed and configured
2. Google Chrome/Chromium installed
3. Playwright/MCP tools available
4. Required dependencies installed (`flutter pub get`)

## Automated Analysis Scripts

### 1. Simple Analysis Script (`simple_analysis.sh`)

This script sets up the basic environment for testing:

```bash
./simple_analysis.sh
```

The script performs these steps:
1. Starts the Flutter web server on port 8080
2. Launches Chrome with remote debugging on port 9225
3. Verifies connectivity to both services
4. Lists available DevTools targets
5. Keeps processes running for manual testing

### 2. Performance Analysis Script (`run_performance_analysis.sh`)

A more comprehensive script for detailed performance analysis:

```bash
./run_performance_analysis.sh
```

## Manual Testing Workflow

### Step 1: Start the Application Environment

Run the simple analysis script:
```bash
./simple_analysis.sh
```

### Step 2: Connect to Chrome DevTools

Once the script is running, you can connect to Chrome DevTools at:
```
http://localhost:9225/
```

From here, you can:
- Click on the page link to inspect the Snooker Score Board application
- Use the DevTools to analyze performance, network requests, and console logs
- Run performance traces and audits

### Step 3: Programmatic Testing with MCP Tools

Using the MCP browser automation tools:

1. **Navigate to the application**:
   ```
   browser_navigate http://localhost:8080
   ```

2. **Take snapshots to understand UI structure**:
   ```
   take_snapshot
   ```

3. **Interact with UI elements**:
   ```
   browser_click <element_uid>
   ```

4. **Monitor console messages**:
   ```
   list_console_messages
   ```

5. **Analyze network requests**:
   ```
   list_network_requests
   ```

## Performance Analysis Steps

### 1. Loading Performance
- Measure First Contentful Paint (FCP)
- Analyze Largest Contentful Paint (LCP)
- Check for render-blocking resources

### 2. Runtime Performance
- Monitor JavaScript execution time
- Analyze rendering performance and frame rates
- Identify memory usage patterns

### 3. Layout Stability
- Check Cumulative Layout Shift (CLS)
- Identify elements causing layout shifts
- Optimize font loading and image display

## Debugging Techniques

### Console Monitoring
- Watch for JavaScript errors
- Monitor Flutter-specific error messages
- Track warning and info logs

### UI Inspection
- Use verbose snapshots to understand element hierarchy
- Check accessibility properties of interactive elements
- Validate focus management and keyboard navigation

### State Analysis
- Monitor application state changes
- Track provider updates and rebuilds
- Identify potential race conditions

## Common Issues and Solutions

### 1. Connection Failures
- Ensure ports are not blocked by firewall
- Check that Flutter server is properly bound to 127.0.0.1
- Verify Chrome is launched with correct debugging flags

### 2. Resource Loading Errors
- Check network panel for 404/500 errors
- Verify CORS configuration for cross-origin requests
- Ensure all assets are properly included in the build

### 3. UI Interaction Problems
- Use detailed snapshots to understand element structure
- Check for overlapping elements that might intercept clicks
- Verify element visibility and enabled states

## Performance Optimization Recommendations

### 1. Asset Optimization
- Implement proper caching headers
- Minify and compress JavaScript bundles
- Optimize image formats and sizes

### 2. Code Splitting
- Lazy load non-critical features
- Split large bundles into smaller chunks
- Preload critical resources

### 3. Rendering Improvements
- Reduce unnecessary widget rebuilds
- Optimize animation performance
- Implement efficient list rendering for game history

## Conclusion

This testing and analysis workflow provides a comprehensive approach to ensuring the Snooker Score Board application performs well and functions correctly across different scenarios. Regular testing using these methods will help maintain application quality and catch performance regressions early.