# Snooker Score Board Analysis Tools

This directory contains tools and scripts for analyzing and testing the Snooker Score Board Flutter web application.

## Contents

1. `simple_analysis.sh` - Basic setup script for testing environment
2. `run_performance_analysis.sh` - Comprehensive performance analysis script
3. `TESTING_GUIDE.md` - Detailed documentation on testing workflows
4. `flutter_web_testing_workflow.md` - Memory file with testing methodologies

## Quick Start

To quickly set up the testing environment:

```bash
# Make scripts executable
chmod +x simple_analysis.sh
chmod +x run_performance_analysis.sh

# Run basic analysis setup
./simple_analysis.sh
```

## Available Documentation

- [TESTING_GUIDE.md](TESTING_GUIDE.md) - Complete guide to testing workflows
- [flutter_web_testing_workflow.md](flutter_web_testing_workflow.md) - Memory file with testing methodologies

## Manual Testing Endpoints

After running the analysis script, you can access:

- **Flutter App**: http://localhost:8080/
- **Chrome DevTools**: http://localhost:9225/

Use these endpoints for manual testing and performance analysis through the Chrome DevTools interface.