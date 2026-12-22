# Mini Chat

A clean, offline-first Flutter chat application built with beginner-friendly code using only built-in Flutter widgets, `StatefulWidget`, and `setState()`. Designed for a 60-minute placement coding assessment.

## Features

- **Chat Header**: Displays "Mini Chat", subtitle "Chat with Ravi", a circular avatar with `R`, and a light/dark theme toggle.
- **Sample Conversation**: Loads 5 English/Telugu sample messages in exact order.
- **Sender Layout**: Ravi's messages appear on the left; your (`Me`) messages appear on the right with distinct bubble colors and automatic line wrapping.
- **Message Input**: Bottom text field (`Type a message...`) with a Send button and Enter-key support.
- **Input Validation**: Trims leading/trailing whitespace and ignores empty or spaces-only messages.
- **Auto-Scrolling**: Automatically scrolls to the newest message after sending.
- **Offline Translation**: Each sample message toggles independently between English and Telugu (`Translate` / `Show English`) with no API or internet connection. Newly typed messages show a disabled `Translation unavailable` button.
- **Timestamps**: Displays a formatted timestamp below every message.
- **Light & Dark Themes**: Readable blue-and-white light theme and high-contrast dark theme.

## Requirements

- Flutter SDK (3.x or later; tested with Flutter 3.47.8)
- Dart SDK (included with Flutter)
- Google Chrome (for web run) or an Android emulator/device

No external packages, API keys, databases, or internet access are required.

## How to Run

1. Open a terminal inside the `mini_chat` project folder.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis:
   ```bash
   flutter analyze
   ```
4. Run widget tests:
   ```bash
   flutter test
   ```
5. Launch the app in Chrome:
   ```bash
   flutter run -d chrome
   ```
   If Chrome is unavailable, run on an available Android device:
   ```bash
   flutter run
   ```

## Project Structure

```text
lib/
  main.dart                 # App entry point, light/dark theme state, MaterialApp
  models/
    chat_message.dart       # ChatMessage data model
  screens/
    chat_screen.dart        # Holds message list, controllers, and core chat logic
  widgets/
    chat_header.dart        # App bar with avatar, title, subtitle, and theme toggle
    chat_bubble.dart        # Reusable message bubble with translate toggle & timestamp
    chat_input.dart         # Reusable bottom input bar with TextField & Send button
test/
  widget_test.dart          # Widget tests covering required features
```

## Core Flutter Concepts Explained

### `StatefulWidget` and `setState()`
A `StatefulWidget` stores mutable data (state) that can change while the app is running.
- `MiniChatApp` holds `_isDarkMode` and flips it inside `setState()` when the theme button is tapped.
- `ChatScreen` holds the `_messages` list. Whenever a message is added or its `isTranslated` flag changes, calling `setState()` tells Flutter to re-run `build()` so the updated UI is displayed immediately.

### `ListView.builder`
`ListView.builder` builds scrollable list items lazily on demand using `itemCount` and `itemBuilder`. Instead of creating every widget up front, Flutter only renders what is needed on screen, which keeps scrolling smooth even as the chat grows.

### `TextEditingController`
`TextEditingController` connects to the `TextField` so we can:
- Read the user's input (`_messageController.text`).
- Clear the field after sending (`_messageController.clear()`).

It is disposed inside `ChatScreen.dispose()` to free resources and prevent memory leaks.

### `ScrollController`
`ScrollController` attaches to `ListView.builder` so we can programmatically scroll to the bottom (`_scrollController.position.maxScrollExtent`) after a new message is added. We wrap the call in `WidgetsBinding.instance.addPostFrameCallback(...)` so the new message is laid out before scrolling. It is also disposed inside `dispose()`.

### How Translation Works Without an API
Each `ChatMessage` stores both `englishText` and a nullable `teluguText`, along with a boolean `isTranslated` flag (default `false`):
- The 5 sample messages include their provided Telugu translations directly in `ChatScreen.initState()`.
- When the user taps **Translate**, `ChatScreen` flips `message.isTranslated` inside `setState()`.
- The bubble renders `message.displayText` (Telugu when `isTranslated` is `true`, English otherwise) and toggles the button label between **Translate** and **Show English**.
- Because `isTranslated` lives on each individual `ChatMessage`, every message translates independently.
- Newly typed messages set `teluguText: null`, so no translation is invented and the button is disabled (`Translation unavailable`).
