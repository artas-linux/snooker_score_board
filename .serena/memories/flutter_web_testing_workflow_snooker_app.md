# Flutter Web Testing Workflow for Snooker Score Board

## Setup Process
1. Clean up existing processes: `pkill -f flutter && fuser -k 8080/tcp`
2. Build the web app: `flutter build web`
3. Run with canvaskit renderer for better Chrome compatibility: `flutter run -d web-server --web-port 8080 --web-hostname 127.0.0.1 --web-renderer canvaskit`
4. The app should be accessible at http://localhost:8080 with title "Snooker Score Board. from GNG boys"

## Verification Steps
- Check that all network requests are successful (main.dart.js, canvaskit.wasm, fonts, etc.)
- Verify the correct title appears in the browser
- Use `curl -s http://localhost:8080` to verify HTML content
- Check for any console errors with browser tools

## Performance Analysis
- Use performance tracing to analyze loading times
- Monitor for any render-blocking resources
- Check cumulative layout shift (CLS) values

## Common Issues
- If app shows wrong title, ensure you're running from correct directory
- If canvaskit renderer causes issues, try html renderer as alternative
- Ensure sufficient wait time after starting app for initialization
- Check for any build errors or warnings during compilation

## Troubleshooting
If the page doesn't load properly:
1. Verify Flutter installation with `flutter doctor`
2. Check that required ports (8080) are available
3. Ensure you're using the correct main.dart file
4. Clean project with `flutter clean` if issues persist