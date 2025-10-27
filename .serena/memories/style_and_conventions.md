# Style and Conventions for Snooker Score Board

## Dart/Flutter Style Guidelines
- Uses standard Flutter/Dart style conventions
- Follows flutter_lints package recommendations
- Includes analysis_options.yaml with standard linting rules
- Uses PascalCase for class names (e.g., GameProvider, SnookerScoreControls)
- Uses camelCase for method and variable names (e.g., addScore, currentGame)
- Uses UpperCamelCase for constants if they are types or classes

## Naming Conventions
- Model classes: PascalCase (Player, Game)
- Provider classes: PascalCase with 'Provider' suffix (GameProvider)
- Widget classes: PascalCase with semantic names (GameBoardScreen, SnookerScoreControls)
- Method names: camelCase (addScore, endGame, applyFoulWithSpecificValue)
- Variable names: camelCase (currentGame, gameProvider, selectedPlayerId)
- Private members: start with underscore (e.g., _currentGame)

## Code Structure
- Models in lib/models/: Data classes with fromMap/toMap methods
- Providers in lib/providers/: State management using ChangeNotifier
- Services in lib/services/: Business logic
- UI components in lib/ui/:
  - screens: Full-screen widgets
  - widgets: Reusable UI components
  - themes: App theming
- Util functions in lib/utils/: Helper functions

## Documentation
- Public classes and methods should have dartdoc comments
- Complex logic should be explained with inline comments
- TODO comments for future improvements

## State Management
- Uses Provider pattern for state management
- GameProvider manages game state and business logic
- Widgets consume provider state using Consumer or Provider.of()

## UI/UX Patterns
- Uses Material Design components
- Emphasizes animations for better user experience
- Responsive design for different screen sizes
- Dark theme support

## Testing
- Unit tests in test/ directory
- Widget tests using Flutter's testing framework
- Uses standard testing structure with testWidgets

## Error Handling
- Uses appropriate exceptions with meaningful messages
- Validates inputs before processing
- Handles edge cases properly

## Accessibility
- Semantic labels in UI components
- Proper contrast ratios for readability
- Support for increased text sizes
- Proper focus management