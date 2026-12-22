import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../utils/offline_translator.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_header.dart';
import '../widgets/chat_input.dart';

/// Main screen that manages chat messages, input handling, scrolling, and translation.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // Controllers for the text input box and the scrollable message list.
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // All chat messages live in this list inside ChatScreen's state.
  late final List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();

    // Initialize the 5 required sample messages in exact order.
    _messages = [
      ChatMessage(
        sender: 'Ravi',
        englishText: 'Good morning!',
        teluguText: 'శుభోదయం!',
        timestamp: DateTime(now.year, now.month, now.day, 9, 30),
      ),
      ChatMessage(
        sender: 'Me',
        englishText: 'How are you?',
        teluguText: 'మీరు ఎలా ఉన్నారు?',
        timestamp: DateTime(now.year, now.month, now.day, 9, 31),
      ),
      ChatMessage(
        sender: 'Ravi',
        englishText: 'I am fine, thank you.',
        teluguText: 'నేను బాగున్నాను, ధన్యవాదాలు.',
        timestamp: DateTime(now.year, now.month, now.day, 9, 32),
      ),
      ChatMessage(
        sender: 'Ravi',
        englishText: 'Are you coming to the meeting?',
        teluguText: 'మీరు సమావేశానికి వస్తున్నారా?',
        timestamp: DateTime(now.year, now.month, now.day, 9, 33),
      ),
      ChatMessage(
        sender: 'Me',
        englishText: 'Yes, I will be there at 10.',
        teluguText: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
        timestamp: DateTime(now.year, now.month, now.day, 9, 34),
      ),
    ];
  }

  @override
  void dispose() {
    // Always dispose controllers to prevent memory leaks.
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Validates input, appends a new message from 'Me', clears input, and scrolls down.
  void _sendMessage() {
    final String trimmedText = _messageController.text.trim();

    // Ignore empty or whitespace-only messages.
    if (trimmedText.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(
        ChatMessage(
          sender: 'Me',
          englishText: trimmedText,
          teluguText: OfflineTranslator.toTelugu(trimmedText),
          timestamp: DateTime.now(),
        ),
      );
    });

    _messageController.clear();
    _scrollToBottom();
  }

  /// Toggles English/Telugu independently for the tapped message.
  void _toggleTranslation(int index) {
    final ChatMessage message = _messages[index];
    if (!message.hasTranslation) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            content: Text(
              'No offline Telugu match for this word.',
            ),
          ),
        );
      return;
    }

    setState(() {
      message.isTranslated = !message.isTranslated;
    });
  }

  /// Smoothly scrolls the ListView to show the newest message.
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChatHeader(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
      ),
      body: Center(
        // Keeps the layout comfortable on wide web/desktop screens while staying full-width on mobile.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  itemCount: _messages.length,
                  itemBuilder: (BuildContext context, int index) {
                    return ChatBubble(
                      message: _messages[index],
                      onToggleTranslate: () => _toggleTranslation(index),
                    );
                  },
                ),
              ),
              ChatInput(
                controller: _messageController,
                onSend: _sendMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
