import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/chat_message.dart';
import '../chat_format.dart';

/// One message: the viewer's own on the end side, the other side's on the
/// start side (so it follows RTL/LTR), with the sender and the time.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    required this.showSender,
    this.mineLabel,
    this.readByOther,
    this.onLongPress,
    this.quoteLabel,
    this.quotedDeleted = false,
    this.onQuoteTap,
  });

  final ChatMessage message;
  final bool isMine;
  final bool showSender;

  /// The name over an end-side message instead of "You" (a reader who is
  /// not one of the two sides shows one side's name there).
  final String? mineLabel;

  /// On the viewer's own sent message: ✓ when sent, ✓✓ once the other side
  /// has read it (as sictm.net shows «قرأتها الشركة»). Null shows no tick.
  final bool? readByOther;

  /// Opens the message's tools (reply, copy, edit, delete, report).
  final VoidCallback? onLongPress;

  /// Who wrote the message this one quotes («أنت» / the other side).
  final String? quoteLabel;

  /// The quoted message has since been deleted.
  final bool quotedDeleted;

  /// Jumps to the quoted message.
  final VoidCallback? onQuoteTap;

  @override
  Widget build(BuildContext context) {
    final background = isMine ? context.colors.primary : context.colors.bgMuted;
    final foreground = isMine
        ? context.colors.onPrimary
        : context.colors.textPrimary;
    final meta = isMine
        ? context.colors.onPrimary
        : context.colors.textSecondary;
    final sender = isMine
        ? (mineLabel ?? context.l10n.chatYou)
        : (message.senderName.trim().isEmpty
              ? context.l10n.chatCustomerFallback
              : message.senderName.trim());
    const radius = Radius.circular(AppRadius.md);

    return Padding(
      padding: EdgeInsets.only(top: showSender ? 10 : 3),
      child: Column(
        crossAxisAlignment: isMine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (showSender)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                sender,
                style: AppTextStyles.labelSmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: GestureDetector(
              onLongPress: onLongPress,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: radius,
                    topEnd: radius,
                    bottomStart: isMine ? radius : const Radius.circular(4),
                    bottomEnd: isMine ? const Radius.circular(4) : radius,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.replyTo != null && !message.deleted)
                      GestureDetector(
                        key: const ValueKey('message-quote'),
                        onTap: onQuoteTap,
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: foreground.withValues(alpha: 0.12),
                            border: const BorderDirectional(
                              start: BorderSide(
                                color: Color(0xFF1FA35C),
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (quoteLabel != null)
                                Text(
                                  quoteLabel!,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: foreground,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              Text(
                                quotedDeleted
                                    ? context.l10n.chatMessageDeleted
                                    : message.replyTo!.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: foreground.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (message.image != null && !message.deleted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: GestureDetector(
                          key: const ValueKey('message-image'),
                          onTap: () => showDialog<void>(
                            context: context,
                            barrierColor: Colors.black87,
                            builder: (dialog) => GestureDetector(
                              onTap: () => Navigator.pop(dialog),
                              child: InteractiveViewer(
                                child: Center(
                                  child: Image.memory(message.image!.bytes),
                                ),
                              ),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 240,
                                maxHeight: 300,
                              ),
                              child: Image.memory(
                                message.image!.bytes,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (message.deleted)
                      Text(
                        context.l10n.chatMessageDeleted,
                        key: const ValueKey('message-deleted'),
                        style: AppTextStyles.body.copyWith(
                          color: foreground.withValues(alpha: 0.75),
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    else if (message.image != null &&
                        message.text == ChatMessage.imageOnlyText)
                      const SizedBox.shrink()
                    else if (onLongPress != null)
                      // Copying is in the long-press menu; plain text keeps
                      // the long press for it.
                      Text(
                        message.text,
                        style: AppTextStyles.body.copyWith(color: foreground),
                      )
                    else
                      SelectableText(
                        message.text,
                        style: AppTextStyles.body.copyWith(color: foreground),
                      ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.editedAt != null && !message.deleted) ...[
                          Text(
                            context.l10n.chatMessageEdited,
                            key: const ValueKey('message-edited'),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: meta,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          formatChatTime(context, message.createdAt),
                          textDirection: TextDirection.ltr,
                          style: AppTextStyles.labelSmall.copyWith(color: meta),
                        ),
                        if (isMine && message.isPending) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.schedule, size: 12, color: meta),
                        ] else if (isMine && readByOther != null) ...[
                          const SizedBox(width: 6),
                          Semantics(
                            label: readByOther!
                                ? context.l10n.siteChatReadByCompany
                                : context.l10n.siteChatSent,
                            child: ExcludeSemantics(
                              child: Text(
                                readByOther! ? '✓✓' : '✓',
                                key: const ValueKey('message-tick'),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: readByOther!
                                      ? const Color(0xFF7BD3F2)
                                      : meta,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
