# AI Doubt Solver - Flutter

An AI tutor chat app where students pick a subject (Maths, Physics, Chemistry, Programming, General) and ask study doubts. Built with **Flutter** as part of a cross-platform portfolio: the same product implemented in Flutter, React Native, native Android and native iOS.

## Features

- Chat with an AI tutor per subject; each subject keeps its own history
- Subject-specific system prompts (step-by-step maths, formulas for physics, code for programming)
- Works with any **OpenAI-compatible** Chat Completions API (OpenAI, Azure OpenAI, Groq, local LLM servers)
- **Offline demo mode**: with no API key the app uses a mock tutor, so it runs out of the box
- Chat history persisted locally and restored on app launch
- Failed questions are marked and can be retried without duplicating them
- Friendly error handling (network, invalid key, rate limit, server errors) with a 30 s timeout
- Only the last 12 messages are sent as context to control token cost
- Typing indicator, auto-scroll, long-press to copy, light/dark theme, accessibility labels
- Unit tests for the core chat logic

## Tech stack

- Flutter 3 / Dart 3, Material 3
- State management: **flutter_bloc (Cubit)** + equatable
- Networking: http
- Persistence: shared_preferences (JSON)
- Testing: flutter_test, mocktail, bloc_test

## Architecture

```
lib/
  core/            app_config.dart (dart-define config), subjects.dart
  data/
    models/        chat_message.dart
    services/      ai_service.dart (AiService, OpenAiCompatibleService, MockAiService)
    repositories/  chat_repository.dart (per-subject persistence)
  presentation/
    cubit/         chat_cubit.dart, chat_state.dart
    screens/       chat_screen.dart
    widgets/       message_bubble.dart, typing_indicator.dart
test/              chat_cubit_test.dart
```

UI -> state holder (ViewModel / Cubit / Redux slice) -> repository / service abstraction -> HTTP API + local storage. The AI provider is behind an interface, so it is swapped for a mock in tests and in demo mode.

## Getting started

```bash
# platform folders (android/ios) are generated locally
flutter create . --project-name ai_doubt_solver --platforms=android,ios
flutter pub get

# demo mode (no key)
flutter run

# real AI answers
flutter run --dart-define=AI_API_KEY=sk-... --dart-define=AI_MODEL=gpt-4o-mini
```

## Tests

```bash
flutter test
```

## Security note

API keys are never committed. They are read at build time from a git-ignored file / build flag. For production, route requests through your own backend so the key never ships inside the app.

## Author

**Reshma Dhawane** - Senior Mobile Developer (Flutter, React Native, Android, iOS)

## License

MIT
