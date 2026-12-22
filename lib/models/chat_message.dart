/// Data model representing a single chat message.
class ChatMessage {
  ChatMessage({
    required this.sender,
    required this.englishText,
    this.teluguText,
    required this.timestamp,
    this.isTranslated = false,
  });

  /// Name of the sender: 'Ravi' or 'Me'.
  final String sender;

  /// Original English text of the message.
  final String englishText;

  /// Optional Telugu translation (null for newly typed messages).
  final String? teluguText;

  /// Time when the message was created or sent.
  final DateTime timestamp;

  /// Tracks whether this message is currently showing its Telugu translation.
  bool isTranslated;

  /// Returns true when the message was sent by the current user.
  bool get isMe => sender == 'Me';

  /// Returns true only when a built-in Telugu translation exists.
  bool get hasTranslation => teluguText != null && teluguText!.isNotEmpty;

  /// Returns the text that should currently be displayed inside the bubble.
  String get displayText {
    if (isTranslated && hasTranslation) {
      return teluguText!;
    }
    return englishText;
  }
}
