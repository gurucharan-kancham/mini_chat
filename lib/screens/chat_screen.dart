import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_message.dart';
import '../utils/offline_translator.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_header.dart';
import '../widgets/chat_input.dart';

/// Main screen managing messages, unread count, persistence, scrolling, and translation.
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
  static const String _storageKey = 'mini_chat_messages';

  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late List<ChatMessage> _messages;

  /// Count of incoming messages not yet read by the user.
  int get _unreadCount =>
      _messages.where((ChatMessage msg) => !msg.isMe && !msg.isRead).length;

  @override
  void initState() {
    super.initState();
    // Show sample messages immediately on first frame, then load any saved history.
    _messages = _buildSampleMessages();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Creates the 5 required sample messages; Ravi's 3 messages start as unread.
  List<ChatMessage> _buildSampleMessages() {
    final DateTime now = DateTime.now();
    return [
      ChatMessage(
        sender: 'Ravi',
        englishText: 'Good morning!',
        teluguText: 'శుభోదయం!',
        timestamp: DateTime(now.year, now.month, now.day, 9, 30),
        isRead: false,
      ),
      ChatMessage(
        sender: 'Me',
        englishText: 'How are you?',
        teluguText: 'మీరు ఎలా ఉన్నారు?',
        timestamp: DateTime(now.year, now.month, now.day, 9, 31),
        isRead: true,
      ),
      ChatMessage(
        sender: 'Ravi',
        englishText: 'I am fine, thank you.',
        teluguText: 'నేను బాగున్నాను, ధన్యవాదాలు.',
        timestamp: DateTime(now.year, now.month, now.day, 9, 32),
        isRead: false,
      ),
      ChatMessage(
        sender: 'Ravi',
        englishText: 'Are you coming to the meeting?',
        teluguText: 'మీరు సమావేశానికి వస్తున్నారా?',
        timestamp: DateTime(now.year, now.month, now.day, 9, 33),
        isRead: false,
      ),
      ChatMessage(
        sender: 'Me',
        englishText: 'Yes, I will be there at 10.',
        teluguText: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
        timestamp: DateTime(now.year, now.month, now.day, 9, 34),
        isRead: true,
      ),
    ];
  }

  /// Restores saved chat history from SharedPreferences (localStorage on web).
  Future<void> _loadMessages() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedJson = prefs.getString(_storageKey);
      if (savedJson == null || savedJson.isEmpty) {
        return;
      }

      final List<dynamic> decoded = jsonDecode(savedJson) as List<dynamic>;
      final List<ChatMessage> loaded = decoded
          .map((dynamic item) =>
              ChatMessage.fromJson(item as Map<String, dynamic>))
          .toList();

      if (!mounted || loaded.isEmpty) {
        return;
      }

      setState(() {
        _messages = loaded;
      });
      _scrollToBottom();
    } catch (_) {
      // Fall back silently to the built-in sample messages if storage is unavailable/corrupt.
    }
  }

  /// Saves the current message list as a JSON string in SharedPreferences.
  Future<void> _saveMessages() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String encoded =
          jsonEncode(_messages.map((ChatMessage m) => m.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Keep the chat usable even if persistence fails.
    }
  }

  /// Marks all messages as read and saves the updated state.
  void _markAllRead() {
    if (_unreadCount == 0) {
      return;
    }

    setState(() {
      for (final ChatMessage message in _messages) {
        message.isRead = true;
      }
    });
    _saveMessages();
  }

  /// Validates input, marks incoming messages read, appends reply, saves, and scrolls down.
  void _sendMessage() {
    final String trimmedText = _messageController.text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    setState(() {
      for (final ChatMessage message in _messages) {
        message.isRead = true;
      }
      _messages.add(
        ChatMessage(
          sender: 'Me',
          englishText: trimmedText,
          teluguText: OfflineTranslator.toTelugu(trimmedText),
          timestamp: DateTime.now(),
          isRead: true,
        ),
      );
    });

    _messageController.clear();
    _saveMessages();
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
    _saveMessages();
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
        unreadCount: _unreadCount,
        onMarkAllRead: _markAllRead,
        onToggleTheme: widget.onToggleTheme,
      ),
      body: Center(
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
