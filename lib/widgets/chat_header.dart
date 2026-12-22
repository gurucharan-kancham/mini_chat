import 'package:flutter/material.dart';

/// Top app bar showing Ravi's avatar, chat title, unread badge, and theme toggle.
class ChatHeader extends StatelessWidget implements PreferredSizeWidget {
  const ChatHeader({
    super.key,
    required this.isDarkMode,
    required this.unreadCount,
    required this.onMarkAllRead,
    required this.onToggleTheme,
  });

  /// Current theme mode flag.
  final bool isDarkMode;

  /// Number of unread incoming messages to show in the app bar badge.
  final int unreadCount;

  /// Callback triggered when the user taps the unread badge to mark messages read.
  final VoidCallback onMarkAllRead;

  /// Callback triggered when the user taps the theme toggle button.
  final VoidCallback onToggleTheme;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final Color appBarColor =
        isDarkMode ? const Color(0xFF1E293B) : const Color(0xFF1565C0);

    return AppBar(
      toolbarHeight: kToolbarHeight + 8,
      backgroundColor: appBarColor,
      foregroundColor: Colors.white,
      elevation: 1,
      titleSpacing: 16,
      title: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isDarkMode ? const Color(0xFF3B82F6) : Colors.white,
            child: Text(
              'R',
              style: TextStyle(
                color: isDarkMode ? Colors.white : const Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Mini Chat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Chat with Ravi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (unreadCount > 0)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Tooltip(
              message: '$unreadCount unread — tap to mark all read',
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onMarkAllRead,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$unreadCount unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        IconButton(
          tooltip: isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
          onPressed: onToggleTheme,
          icon: Icon(
            isDarkMode ? Icons.light_mode : Icons.dark_mode,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
