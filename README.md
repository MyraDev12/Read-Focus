# ReadFocus

ReadFocus is a Calm Minimal reading timer and tracker app built with Flutter and Riverpod. It helps users build consistent reading habits by timing reading sessions, managing books, tracking reading history, and exporting reports.

## Features

- Onboarding flow with smooth animations
- Reading timer with start, pause, reset controls, and progress indicator
- Manage books: add, edit, delete, view reading progress
- Add manual reading sessions with date/time, duration, book selection, and notes
- View reading history with search and calendar filters
- Export reading reports as PDF with charts and session details
- Settings for theme mode, notifications, default session duration, font size
- Responsive UI with Calm Minimal design and Inter font
- Persistent local storage using shared_preferences and JSON files
- Audio cues for timer events using audioplayers
- Animated page transitions across the app

## Technology Stack

- Flutter SDK (>=2.17.0 <3.0.0)
- Riverpod for state management
- Google Fonts (Inter)
- percent_indicator for circular progress
- fl_chart for charts
- shared_preferences for persistence
- intl for date/time formatting
- path_provider for local file paths
- pdf and printing for PDF export
- audioplayers for sound effects

## Prerequisites

- Flutter SDK version 3.7.0 or later
- Android Studio or Xcode (for Android/iOS builds)
- Device or emulator/simulator for testing

## Installation

Clone the repository:

    git clone https://github.com/yourusername/read_focus.git
    cd read_focus

Install dependencies:

    flutter pub get

## Configuration

Create a `.env` file from `.env.example` if you plan to use any environment variables (currently placeholders).

No additional configuration is required for basic usage.

## Running the Application

Run on Android device or emulator:

    flutter run

Run on iOS device or simulator:

    flutter run

Build APK for release:

    flutter build apk --release

Build iOS archive for release (requires MacOS):

    flutter build ios --release

## Usage Examples

- Upon first launch, complete the onboarding flow by swiping through the pages or tapping Next.
- Use the Timer screen to start reading sessions with audio cues.
- Add books from the Books screen and track progress.
- Add manual sessions through the Add Session screen.
- View and manage reading history with filters and search.
- Export your reading data as a PDF report.
- Customize settings including theme and notifications.

## Troubleshooting

- **App crashes on startup:** Ensure Flutter SDK is installed and dependencies are up to date (`flutter pub get`).
- **Data not saving:** Check device storage permissions.
- **PDF export fails:** Ensure device has sufficient storage and permissions.
- **Audio not playing:** Check device volume and permissions.

## Project Structure

- `lib/main.dart`: Entry point of the app
- `lib/theme/app_theme.dart`: Theme definitions
- `lib/routes/app_routes.dart`: Named routes and route generator
- `lib/models/`: Data models (Book, ReadingSession)
- `lib/providers/`: Riverpod providers for state management
- `lib/services/`: Services for audio, PDF generation, and storage
- `lib/widgets/`: Reusable widgets for UI components
- `lib/screens/`: UI screens for onboarding, home, timer, books, history, export, settings
- `assets/`: (Optional) Assets like fonts or images if added
- `test/`: Unit and widget tests

## Testing

Run all tests with:

    flutter test

Tests include:

- Provider unit tests for books and sessions
- Widget tests for onboarding and timer screens
- Service test for PDF generation

## Contribution Guidelines

Contributions are welcome! Please follow these guidelines:

- Fork the repository and create feature branches.
- Write clear commit messages.
- Include tests for new features or bug fixes.
- Follow the existing code style and best practices.
- Submit pull requests with detailed descriptions.

## License

[MIT License](LICENSE)
