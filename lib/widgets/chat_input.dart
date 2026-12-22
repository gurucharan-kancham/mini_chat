import 'package:flutter/material.dart';

/// Bottom input bar with a text field and a Send button disabled when empty.
class ChatInput extends StatelessWidget {
  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  /// Controller managed and disposed by ChatScreen.
  final TextEditingController controller;

  /// Callback triggered when the user taps Send or presses Enter.
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color barColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color fieldFillColor =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final Color hintColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final Color sendButtonColor =
        isDark ? const Color(0xFF2563EB) : const Color(0xFF1565C0);
    final Color disabledButtonColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1);
    final Color disabledIconColor =
        isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    return Container(
      decoration: BoxDecoration(
        color: barColor,
        border: Border(
          top: BorderSide(color: borderColor, width: 0.8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.send,
                  maxLines: 1,
                  onSubmitted: (_) => onSend(),
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: TextStyle(color: hintColor),
                    filled: true,
                    fillColor: fieldFillColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: sendButtonColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Rebuilds only the Send button whenever text changes.
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (BuildContext context, TextEditingValue value, _) {
                  final bool canSend = value.text.trim().isNotEmpty;
                  return Material(
                    color: canSend ? sendButtonColor : disabledButtonColor,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Send message',
                      onPressed: canSend ? onSend : null,
                      icon: Icon(
                        Icons.send,
                        color: canSend ? Colors.white : disabledIconColor,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
