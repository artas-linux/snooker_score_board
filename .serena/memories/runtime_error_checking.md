# Runtime Error Checking for Snooker Score Board

## Getting Runtime Errors

To get runtime errors for the Snooker Score Board project, you need to connect to the Dart Tooling Daemon (DTD) first. Here's the process:

1. First, ensure the application is running (either in debug mode or connected to a development session)
2. Get the DTD URI from your IDE or development environment (usually available via a "Copy DTD Uri to clipboard" action)
3. Connect to the daemon using the URI:
   - If you have the URI, use the `connect_dart_tooling_daemon` function with the URI
4. Once connected, you can use the `get_runtime_errors` function to retrieve the most recent runtime errors

## Connecting to the Dart Tooling Daemon

The Dart Tooling Daemon provides real-time information about your application during development. You need to connect to it to get runtime errors:

- Use `connect_dart_tooling_daemon` with the URI from your IDE
- If connection is lost, always request a new URI first before reconnecting
- The URI typically follows a pattern like `ws://127.0.0.1:XXXXX/dart-XXXXX`

## Getting Runtime Errors

After connecting to the DTD, use the `get_runtime_errors` function to retrieve runtime errors:

- Call `get_runtime_errors` to fetch the current runtime errors
- Use the `clearRuntimeErrors` parameter to clear old errors if needed
- This will return any errors that occurred during runtime execution

## Common Runtime Error Scenarios in This Project

- Null reference errors when accessing game state before initialization
- Player ID mismatches in scoring operations
- UI state inconsistencies during animations
- Issues with game timer functionality
- Problems with foul value calculations
- Errors related to century break detection
- Issues with game history persistence

## Debugging Tips

- Make sure the game is properly initialized before testing scoring functions
- Check player IDs are correctly passed between UI and GameProvider
- Verify that all state changes are properly handled with notifyListeners()
- Be aware that some errors might only appear in specific game states (e.g. when no active game exists)