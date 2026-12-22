import 'package:flutter/material.dart';

import '../models/chat_message.dart';

/// Displays one chat message with sender name, text, translate button, and timestamp.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.onToggleTranslate,
  });

  /// The message data to render.
  final ChatMessage message;

  /// Callback called when the user taps Translate / Show English.
  final VoidCallback onToggleTranslate;

  /// Formats a DateTime into a simple 12-hour string like "9:30 AM".
  String _formatTimestamp(DateTime timestamp) {
    final int hour24 = timestamp.hour;
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String minute = timestamp.minute.toString().padLeft(2, '0');
    final String period = hour24 >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isMe = message.isMe;

    // Choose readable bubble and text colors for both light and dark themes.
    final Color bubbleColor;
    final Color textColor;
    final Color senderColor;
    final Color actionColor;
    final Color borderColor;

    if (isMe) {
      bubbleColor =
          isDark ? const Color(0xFF1D4ED8) : const Color(0xFF1976D2);
      textColor = Colors.white;
      senderColor = Colors.white70;
      actionColor = Colors.white;
      borderColor = Colors.transparent;
    } else {
      bubbleColor = isDark ? const Color(0xFF1E293B) : Colors.white;
      textColor = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);
      senderColor = isDark ? const Color(0xFF93C5FD) : const Color(0xFF1565C0);
      actionColor = isDark ? const Color(0xFF60A5FA) : const Color(0xFF1565C0);
      borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFD6E4F5);
    }

    final Color timestampColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color disabledColor =
        isMe ? Colors.white60 : (isDark ? const Color(0xFF64748B) : Colors.grey);

    // Keep bubbles from stretching too wide on larger screens.
    final double maxBubbleWidth =
        (MediaQuery.of(context).size.width * 0.78).clamp(200.0, 460.0);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  border: Border.all(color: borderColor),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isMe ? 16 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sender name
                    Text(
                      message.sender,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: senderColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Message text (wraps automatically for long lines)
                    Text(
                      message.displayText,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Translate button or disabled unavailable indicator
                    if (message.hasTranslation)
                      TextButton.icon(
                        onPressed: onToggleTranslate,
                        style: TextButton.styleFrom(
                          foregroundColor: actionColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.translate, size: 14),
                        label: Text(
                          message.isTranslated ? 'Show English' : 'Translate',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: null,
                        style: TextButton.styleFrom(
                          disabledForegroundColor: disabledColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.translate, size: 14),
                        label: const Text(
                          'Translation unavailable',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 3),
            // Timestamp displayed below each message bubble
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                _formatTimestamp(message.timestamp),
                style: TextStyle(
                  fontSize: 11,
                  color: timestampColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
