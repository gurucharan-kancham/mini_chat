import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mini_chat/main.dart';
import 'package:mini_chat/widgets/chat_bubble.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('displays header and all 5 sample messages in order and alignment',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MiniChatApp());

    // Header checks
    expect(find.text('Mini Chat'), findsOneWidget);
    expect(find.text('Chat with Ravi'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);

    // Sample message order checks
    final List<String> expectedMessages = [
      'Good morning!',
      'How are you?',
      'I am fine, thank you.',
      'Are you coming to the meeting?',
      'Yes, I will be there at 10.',
    ];

    double previousY = -1;
    for (final String text in expectedMessages) {
      final Finder messageFinder = find.text(text);
      expect(messageFinder, findsOneWidget);

      final double currentY = tester.getTopLeft(messageFinder).dy;
      expect(currentY, greaterThan(previousY));
      previousY = currentY;
    }

    // Alignment checks: Ravi on left, Me on right
    final List<ChatBubble> bubbles =
        tester.widgetList<ChatBubble>(find.byType(ChatBubble)).toList();

    expect(bubbles.length, 5);
    for (int i = 0; i < bubbles.length; i++) {
      final Align bubbleAlign = tester.widget<Align>(
        find
            .descendant(
              of: find.byType(ChatBubble).at(i),
              matching: find.byType(Align),
            )
            .first,
      );
      final Alignment expectedAlignment =
          (i == 1 || i == 4) ? Alignment.centerRight : Alignment.centerLeft;
      expect(bubbleAlign.alignment, expectedAlignment);
    }

    // Timestamps appear below the sample messages
    expect(find.text('9:30 AM'), findsOneWidget);
    expect(find.text('9:34 AM'), findsOneWidget);
  });

  testWidgets('sends trimmed message, clears input, and translates offline',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send);

    await tester.enterText(inputField, '   See you soon!   ');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    // Trimmed message appears in the list
    expect(find.text('See you soon!'), findsOneWidget);

    // Input field is cleared
    final TextField fieldWidget = tester.widget<TextField>(inputField);
    expect(fieldWidget.controller?.text, isEmpty);

    // New message shows right alignment and active Translate button
    final Finder newBubble = find.ancestor(
      of: find.text('See you soon!'),
      matching: find.byType(ChatBubble),
    );
    final Align newBubbleAlign = tester.widget<Align>(
      find.descendant(of: newBubble, matching: find.byType(Align)).first,
    );
    expect(newBubbleAlign.alignment, Alignment.centerRight);

    await tester.tap(
      find.descendant(of: newBubble, matching: find.text('Translate')),
    );
    await tester.pump();

    expect(find.text('త్వరలో కలుద్దాం!'), findsOneWidget);
    expect(find.text('Show English'), findsOneWidget);

    // Toggle back to English
    await tester.tap(find.text('Show English'));
    await tester.pump();
    expect(find.text('See you soon!'), findsOneWidget);

    // Exact sample phrase without punctuation ("how are you") translates offline
    await tester.enterText(inputField, 'how are you');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    final Finder howAreYouBubble = find.ancestor(
      of: find.text('how are you'),
      matching: find.byType(ChatBubble),
    );
    await tester.tap(
      find.descendant(of: howAreYouBubble, matching: find.text('Translate')),
    );
    await tester.pump();
    expect(find.text('మీరు ఎలా ఉన్నారు'), findsOneWidget);

    // Word-by-word offline translation for custom sentence
    await tester.enterText(inputField, 'I am going home today');
    await tester.pump();
    await tester.tap(sendButton);
    await tester.pumpAndSettle();

    final Finder customBubble = find.ancestor(
      of: find.text('I am going home today'),
      matching: find.byType(ChatBubble),
    );
    await tester.tap(
      find.descendant(of: customBubble, matching: find.text('Translate')),
    );
    await tester.pump();
    expect(find.text('నేను ఉన్నాను వెళ్తున్నాను ఇల్లు ఈరోజు'), findsOneWidget);
  });

  testWidgets('rejects empty and whitespace-only messages',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);
    final Finder sendButton = find.byIcon(Icons.send);

    final int initialCount =
        tester.widgetList<ChatBubble>(find.byType(ChatBubble)).length;

    // Empty message
    await tester.tap(sendButton);
    await tester.pump();
    expect(
      tester.widgetList<ChatBubble>(find.byType(ChatBubble)).length,
      initialCount,
    );

    // Spaces-only message
    await tester.enterText(inputField, '     ');
    await tester.pump();
    final IconButton disabledBtn = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.send),
        matching: find.byType(IconButton),
      ),
    );
    expect(disabledBtn.onPressed, isNull);
    await tester.tap(sendButton);
    await tester.pump();
    expect(
      tester.widgetList<ChatBubble>(find.byType(ChatBubble)).length,
      initialCount,
    );

    // Valid text enables the Send button
    await tester.enterText(inputField, 'Hi');
    await tester.pump();
    final IconButton enabledBtn = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.send),
        matching: find.byType(IconButton),
      ),
    );
    expect(enabledBtn.onPressed, isNotNull);
  });

  testWidgets('shows unread count in app bar and clears when tapped',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    // Ravi's 3 initial sample messages are unread.
    expect(find.text('3 unread'), findsOneWidget);

    await tester.tap(find.text('3 unread'));
    await tester.pumpAndSettle();

    expect(find.text('3 unread'), findsNothing);
  });

  testWidgets('persists sent messages across app restarts',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Saved after restart');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    // Simulate restarting the app with a brand-new widget tree.
    await tester.pumpWidget(const MiniChatApp(key: ValueKey('restarted')));
    await tester.pumpAndSettle();

    expect(find.text('Saved after restart'), findsOneWidget);
    expect(find.text('3 unread'), findsNothing);
  });

  testWidgets('sends message on Enter key and auto-scrolls to newest message',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MiniChatApp());

    final Finder inputField = find.byType(TextField);

    // Add enough messages to overflow the viewport.
    for (int i = 1; i <= 8; i++) {
      await tester.enterText(inputField, 'Extra message $i');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
    }

    // Latest message is visible on screen after automatic scroll.
    expect(find.text('Extra message 8'), findsOneWidget);

    final ListView listView = tester.widget<ListView>(find.byType(ListView));
    final ScrollController? controller = listView.controller;
    expect(controller, isNotNull);
    expect(controller!.position.pixels, controller.position.maxScrollExtent);
  });

  testWidgets('toggles English and Telugu translation independently per message',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());

    final Finder firstBubble = find.byType(ChatBubble).at(0);
    final Finder secondBubble = find.byType(ChatBubble).at(1);

    // Toggle first message to Telugu
    await tester.tap(
      find.descendant(of: firstBubble, matching: find.text('Translate')),
    );
    await tester.pump();

    expect(find.text('శుభోదయం!'), findsOneWidget);
    expect(
      find.descendant(of: firstBubble, matching: find.text('Show English')),
      findsOneWidget,
    );

    // Second message remains in English independently
    expect(find.text('How are you?'), findsOneWidget);
    expect(
      find.descendant(of: secondBubble, matching: find.text('Translate')),
      findsOneWidget,
    );

    // Toggle first message back to English
    await tester.tap(
      find.descendant(of: firstBubble, matching: find.text('Show English')),
    );
    await tester.pump();

    expect(find.text('Good morning!'), findsOneWidget);
  });

  testWidgets('toggles between light and dark themes',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniChatApp());

    MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byIcon(Icons.light_mode));
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
  });

  testWidgets('renders cleanly on narrow mobile viewports with keyboard open',
      (WidgetTester tester) async {
    for (final Size size in [const Size(360, 740), const Size(320, 640)]) {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            viewInsets: EdgeInsets.only(bottom: 280),
            padding: EdgeInsets.only(top: 24, bottom: 20),
          ),
          child: MiniChatApp(key: ValueKey(size)),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll down to bring the last sample message into view (like a real phone with keyboard open).
      final Finder lastMessage = find.text('Yes, I will be there at 10.');
      await tester.scrollUntilVisible(
        lastMessage,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      final Finder lastBubble = find.ancestor(
        of: lastMessage,
        matching: find.byType(ChatBubble),
      );
      final Finder lastTranslate = find.descendant(
        of: lastBubble,
        matching: find.text('Translate'),
      );
      await tester.tap(lastTranslate);
      await tester.pumpAndSettle();
      expect(find.text('అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.'), findsOneWidget);

      // Send a long message on the narrow screen.
      await tester.enterText(
        find.byType(TextField),
        'Superlongmobilemessagewithoutanyoverflowcheck!',
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      // Toggle dark mode on mobile width.
      await tester.tap(find.byIcon(Icons.dark_mode));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'Unexpected error at $size');
    }
  });
}
