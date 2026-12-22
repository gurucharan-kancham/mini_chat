/// Data model representing a single chat message.
class ChatMessage {
  ChatMessage({
    required this.sender,
    required this.englishText,
    this.teluguText,
    required this.timestamp,
    this.isTranslated = false,
    this.isRead = true,
  });

  /// Name of the sender: 'Ravi' or 'Me'.
  final String sender;

  /// Original English text of the message.
  final String englishText;

  /// Optional Telugu translation.
  final String? teluguText;

  /// Time when the message was created or sent.
  final DateTime timestamp;

  /// Tracks whether this message is currently showing its Telugu translation.
  bool isTranslated;

  /// Tracks whether an incoming message has been read by the user.
  bool isRead;

  /// Returns true when the message was sent by the current user.
  bool get isMe => sender == 'Me';

  /// Returns true only when a built-in or offline Telugu translation exists.
  bool get hasTranslation => teluguText != null && teluguText!.isNotEmpty;

  /// Returns the text that should currently be displayed inside the bubble.
  String get displayText {
    if (isTranslated && hasTranslation) {
      return teluguText!;
    }
    return englishText;
  }

  /// Converts this message into a JSON-compatible map for local storage.
  Map<String, dynamic> toJson() {
    return {
      'sender': sender,
      'englishText': englishText,
      'teluguText': teluguText,
      'timestamp': timestamp.toIso8601String(),
      'isTranslated': isTranslated,
      'isRead': isRead,
    };
  }

  /// Recreates a message from a saved JSON map.
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      sender: json['sender'] as String,
      englishText: json['englishText'] as String,
      teluguText: json['teluguText'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isTranslated: (json['isTranslated'] as bool?) ?? false,
      isRead: (json['isRead'] as bool?) ?? true,
    );
  }
}
