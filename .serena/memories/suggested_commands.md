# Suggested Commands for Snooker Score Board Development

## Setup and Development
- `mise run setup` - Initial project setup
- `mise run install` - Install dependencies
- `mise run dev` - Start development server
- `mise run dev-web` - Start web development server
- `mise run restart-web` - Restart web development server
- `mise run kill-port` - Kill processes on port 8080 and Flutter/Dart processes
- `mise run clean-run-web` - Kill old processes and run web server

## Testing and Code Quality
- `mise run test` - Run tests with coverage
- `mise run fix` - Analyze, format, and fix code
- `mise run coverage` - Generate HTML coverage report
- `flutter test` - Run Flutter tests
- `dart format lib/ test/` - Format code
- `flutter analyze` - Analyze code

## Building and Release
- `mise run build-android` - Build Android APK/AAB
- `mise run build-ios` - Build iOS IPA
- `mise run build-web` - Build web version
- `flutter build apk --release` - Build Android release
- `flutter build ipa --release` - Build iOS release
- `flutter build web --release` - Build web release

## Code Generation
- `mise run gen` - Run code generation
- `mise run watch` - Watch for file changes and auto-generate code

## Maintenance
- `mise run clean` - Clean project
- `mise run upgrade` - Upgrade dependencies

## AI Development Tools
- `mise run mcp` - Start Model Context Protocol DevTools
- `mise run web-ai` - Launch Flutter Web + MCP AI Integration Mode
- `mise run web-debug` - Debug Flutter Web App with Chrome DevTools and Playwright MCP
- `mise run mcp-all` - Start All Model Context Protocol Servers

## Direct Flutter Commands
- `flutter run` - Run in debug mode
- `flutter run -d google-chrome-stable` - Run web version in Chrome
- `flutter run -d web-server --web-port 8080` - Run web server