# Snooker Score Board Project Information

## Purpose
The Snooker Score Board is a Flutter application for maintaining a scoreboard while playing snooker. It supports 2+ players to track scores in real-time, detect and highlight century breaks, and persist game history. The app features a professional, aesthetically pleasing UI with Flutter-based animations.

## Tech Stack
- Flutter SDK (version 3.35.5 or higher)
- Dart SDK
- Provider package for state management
- Shared preferences for data persistence
- SQLite for database operations
- UUID for unique identifiers
- Animations and flutter_spinkit for UI effects
- Animate_do for animations
- Build_runner for code generation

## Key Features
- Multi-player support (2+ players)
- Snooker-specific scoring (ball values: Red=1, Yellow=2, Green=3, Brown=4, Blue=5, Pink=6, Black=7)
- Frame tracking and management
- Break tracking with century break detection
- AI-assisted development with zen-mcp-server integration
- Foul penalty handling
- Game history storage and retrieval
- Undo functionality for scores
- Player selection and highlighting
- Dark-themed emoji-based ball selection popup

## Project Structure
```
snooker_score_board/
├── lib/
│   ├── models/           # Data models (Player, Game)
│   ├── providers/        # State management (GameProvider)
│   ├── services/         # Business logic services
│   ├── ui/              # User interface components
│   │   ├── screens/     # Game screens (NewGame, GameBoard, Results, History)
│   │   ├── themes/      # App theming
│   │   └── widgets/     # Reusable UI components (SnookerScoreControls, ColorBallSelector)
│   └── utils/           # Utility functions
├── test/                # Unit and integration tests
├── pubspec.yaml         # Project dependencies and config
└── .mise.toml          # Task automation
```

## AI-Assisted Development
This project leverages the zen-mcp-server for AI-assisted development workflows, providing:
- Intelligent code suggestions and completions
- Context-aware assistance based on project structure
- Session tracking and analytics for development patterns
- Enhanced debugging and code review capabilities
- Automated documentation and testing generation