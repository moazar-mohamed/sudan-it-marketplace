import 'dart:typed_data';

import 'chat_conversation.dart';

/// A picture sent in a chat: a compressed JPEG kept in the message itself
/// (no Storage on this plan; the rules allow 400 KB), with its size.
class ChatImage {
  const ChatImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;

  /// What the app aims for, and the most the rules accept.
  static const targetBytes = 250000;
  static const maxBytes = 400000;
}

/// The message a reply quotes: its id, the start of its text, who wrote it.
class ChatReply {
  const ChatReply({
    required this.id,
    required this.text,
    required this.senderRole,
  });

  final String id;
  final String text;
  final ChatParticipantRole senderRole;

  /// How much of the quoted text a reply keeps (the rules allow 200).
  static String excerpt(String text) =>
      text.length > 140 ? '${text.substring(0, 140)}…' : text;
}

/// One text message in a conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.createdAt,
    this.isPending = false,
    this.replyTo,
    this.editedAt,
    this.deleted = false,
    this.editCount = 0,
    this.image,
  });

  final String id;
  final String senderId;
  final ChatParticipantRole senderRole;
  final String senderName;
  final String text;
  final DateTime createdAt;

  /// Written on this device but not yet confirmed by the server.
  final bool isPending;

  /// The earlier message this one answers, if any.
  final ChatReply? replyTo;

  /// When its sender last edited it (within [editWindow] of sending).
  final DateTime? editedAt;

  /// Deleted by its sender: the text is gone, «حُذفت هذه الرسالة» shows.
  final bool deleted;

  /// How many edits or deletions it has had (each kept for Platform Admin).
  final int editCount;

  /// A picture sent with it.
  final ChatImage? image;

  /// The text of a picture sent without a caption (previews and pushes show
  /// it; the bubble shows only the picture).
  static const imageOnlyText = '📷 صورة';

  /// How long after sending its sender may still edit it (as the rules).
  static const editWindow = Duration(minutes: 15);

  /// Whether [userId] (its sender) may still edit it at [now].
  bool canBeEditedBy(String? userId, DateTime now) =>
      userId != null &&
      userId == senderId &&
      !deleted &&
      !isPending &&
      now.difference(createdAt) < editWindow;

  /// Longest message the app (and the security rules) accept.
  static const maxLength = 2000;
}
