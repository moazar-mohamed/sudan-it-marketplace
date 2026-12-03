import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/receipt_image_compressor.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../orders/presentation/order_details_screen.dart';
import '../../orders/presentation/order_labels.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../service_requests/presentation/service_request_details_screen.dart';
import '../../service_requests/presentation/service_request_labels.dart';
import '../../service_requests/presentation/service_request_providers.dart';
import '../../chat_block/chat_block.dart';
import '../../orders/domain/entities/order_entity.dart';
import '../../service_requests/domain/entities/service_request.dart';
import '../domain/entities/chat_conversation.dart';
import '../domain/entities/chat_message.dart';
import 'chat_actions.dart';
import 'widgets/chat_item_card.dart';
import 'chat_format.dart';
import 'chat_providers.dart';
import 'widgets/message_bubble.dart';
import 'widgets/report_message.dart';
import '../../../core/widgets/jump_to_latest.dart';

/// The realtime text conversation of one service request, order or question
/// asked before ordering, seen by the customer or by the company ([role]).
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.chatId, required this.role});

  final String chatId;
  final ChatParticipantRole role;

  static final _onScreen = <String>{};

  /// Whether this conversation is open right now (a push about it then needs
  /// no banner: the message is already appearing).
  static bool isOnScreen(String chatId) => _onScreen.contains(chatId);

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  bool _sending = false;
  bool _markingRead = false;

  /// The message being answered, or edited, from the composer.
  ChatMessage? _replyTo;
  ChatMessage? _editing;

  /// What was being typed before an edit took the box.
  String _savedText = '';

  /// A picture chosen to send (already compressed).
  ChatImage? _picture;
  bool _preparing = false;

  /// Lets a picture be chosen from the gallery or taken with the camera,
  /// then shrinks it like a receipt, but smaller (the rules allow 400 KB).
  Future<void> _choosePicture() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chatPictureGallery),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.chatPictureCamera),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null || !mounted) return;
    setState(() => _preparing = true);
    try {
      final shrunk = await const ReceiptImageCompressor(
        targetBytes: ChatImage.targetBytes,
        maxBytes: ChatImage.maxBytes,
      ).compress(await picked.readAsBytes(), fileName: picked.name);
      if (!mounted) return;
      setState(
        () => _picture = ChatImage(
          bytes: shrunk.bytes,
          width: shrunk.width,
          height: shrunk.height,
        ),
      );
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, l10n.chatPictureFailed, tone: AppTone.error);
      }
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  @override
  void initState() {
    super.initState();
    ChatScreen._onScreen.add(widget.chatId);
    ref.listenManual(
      chatConversationProvider(widget.chatId),
      (_, next) => _markReadIfNeeded(next.asData?.value),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    ChatScreen._onScreen.remove(widget.chatId);
    _controller.dispose();
    super.dispose();
  }

  /// Keeps this side's read marker current while the conversation is open,
  /// so new messages from the other side never stay "unread" here.
  Future<void> _markReadIfNeeded(ChatConversation? conversation) async {
    if (conversation == null ||
        _markingRead ||
        !conversation.isUnreadFor(widget.role)) {
      return;
    }
    _markingRead = true;
    await ref
        .read(chatActionsProvider)
        .markRead(chatId: conversation.id, role: widget.role);
    if (mounted) _markingRead = false;
  }

  /// True while older messages are being read (the item card shrinks).
  bool _readingBack = false;

  Future<void> _send(ChatConversation conversation) async {
    final text = _controller.text.trim();
    if ((text.isEmpty && _picture == null) || _sending) return;
    setState(() => _sending = true);
    final editing = _editing;
    final error = editing != null
        ? await ref
              .read(chatActionsProvider)
              .edit(chatId: conversation.id, message: editing, text: text)
        : await ref
              .read(chatActionsProvider)
              .send(
                conversation: conversation,
                role: widget.role,
                text: text,
                replyTo: _replyTo,
                image: _picture,
              );
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      showAppSnackBar(
        context,
        editing != null ? context.l10n.chatEditWindowOver : error,
        tone: AppTone.error,
      );
      return;
    }
    setState(() {
      _controller.text = editing != null ? _savedText : '';
      _replyTo = null;
      _editing = null;
      if (editing == null) _picture = null;
    });
  }

  void _cancelDraft() {
    setState(() {
      if (_editing != null) _controller.text = _savedText;
      _replyTo = null;
      _editing = null;
    });
  }

  /// The message's tools, from a long press: reply, copy, and for the
  /// viewer's own message edit (within 15 minutes) and delete.
  Future<void> _openMessageTools(
    ChatConversation conversation,
    ChatMessage message,
  ) async {
    if (message.deleted || message.isPending) return;
    final l10n = context.l10n;
    final me = ref.read(currentUserIdProvider);
    final mine = me != null && message.senderId == me;
    final canEdit = message.canBeEditedBy(me, DateTime.now());
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('message-action-reply'),
              leading: const Icon(Icons.reply),
              title: Text(l10n.chatActionReply),
              onTap: () => Navigator.pop(sheet, 'reply'),
            ),
            ListTile(
              key: const ValueKey('message-action-copy'),
              leading: const Icon(Icons.copy_outlined),
              title: Text(l10n.chatActionCopy),
              onTap: () => Navigator.pop(sheet, 'copy'),
            ),
            if (canEdit)
              ListTile(
                key: const ValueKey('message-action-edit'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.chatActionEdit),
                onTap: () => Navigator.pop(sheet, 'edit'),
              ),
            if (!mine)
              ListTile(
                key: const ValueKey('message-action-report'),
                leading: Icon(
                  Icons.flag_outlined,
                  color: context.colors.errorText,
                ),
                title: Text(
                  l10n.chatActionReport,
                  style: TextStyle(color: context.colors.errorText),
                ),
                onTap: () => Navigator.pop(sheet, 'report'),
              ),
            if (mine)
              ListTile(
                key: const ValueKey('message-action-delete'),
                leading: Icon(
                  Icons.delete_outline,
                  color: context.colors.errorText,
                ),
                title: Text(
                  l10n.chatActionDelete,
                  style: TextStyle(color: context.colors.errorText),
                ),
                onTap: () => Navigator.pop(sheet, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'reply':
        setState(() {
          if (_editing != null) _controller.text = _savedText;
          _editing = null;
          _replyTo = message;
        });
      case 'copy':
        await Clipboard.setData(ClipboardData(text: message.text));
        if (mounted) showAppSnackBar(context, l10n.chatCopied);
      case 'edit':
        setState(() {
          if (_editing == null) _savedText = _controller.text;
          _replyTo = null;
          _editing = message;
          _controller.text = message.text;
        });
      case 'report':
        await reportChatMessage(
          context,
          ref,
          chatId: conversation.id,
          messageId: message.id,
          text: message.text,
          senderRole: message.senderRole.value,
          otherName: widget.role == ChatParticipantRole.customer
              ? conversation.companyName
              : conversation.customerName,
        );
      case 'delete':
        final sure = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            content: Text(l10n.chatDeleteConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l10n.chatDraftCancel),
              ),
              TextButton(
                key: const ValueKey('message-delete-confirm'),
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(
                  l10n.chatActionDelete,
                  style: TextStyle(color: context.colors.errorText),
                ),
              ),
            ],
          ),
        );
        if (sure != true || !mounted) return;
        final error = await ref
            .read(chatActionsProvider)
            .delete(chatId: conversation.id, message: message);
        if (error != null && mounted) {
          showAppSnackBar(context, error, tone: AppTone.error);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final conversationAsync = ref.watch(
      chatConversationProvider(widget.chatId),
    );
    final conversation = conversationAsync.asData?.value;

    final isCustomer = widget.role == ChatParticipantRole.customer;
    final counterpart = conversation == null
        ? ''
        : isCustomer
        ? conversation.companyName
        : (conversation.customerName.trim().isEmpty
              ? context.l10n.chatCustomerFallback
              : conversation.customerName);

    final pair = (
      customerId: conversation?.customerId ?? '',
      companyId: conversation?.companyId ?? '',
      technicianId: '',
    );
    final workOpen =
        conversation != null && _isWorkOpen(ref, conversation);
    final blocked = chatBlockState(
      ref.watch(chatBlockProvider(pair)).asData?.value,
      isCustomer: isCustomer,
      workOpen: workOpen,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              counterpart.isEmpty ? context.l10n.navChats : counterpart,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (conversation != null &&
                chatSubject(context, conversation).isNotEmpty)
              Text(
                chatSubject(context, conversation),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                // Readable on the app bar's own colour.
                style: AppTextStyles.caption.copyWith(
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
              ),
          ],
        ),
        actions: [
          if (conversation != null)
            _DetailsButton(conversation: conversation, isCustomer: isCustomer),
          if (conversation != null)
            ChatBlockMenu(
              pair: pair,
              isCustomer: isCustomer,
              name: counterpart,
              workOpen: workOpen,
            ),
        ],
      ),
      body: conversationAsync.when(
        loading: () => const AppLoadingState(),
        error: (_, _) => AppErrorState(
          message: context.l10n.chatLoadFailed,
          onRetry: () =>
              ref.invalidate(chatConversationProvider(widget.chatId)),
        ),
        data: (conversation) => conversation == null
            ? AppErrorState(message: context.l10n.chatNotFound)
            : Column(
                children: [
                  _StatusBar(conversation: conversation),
                  ChatItemCard(
                    conversation: conversation,
                    isCustomer: isCustomer,
                    compact: _readingBack,
                  ),
                  Expanded(
                    // The list is reversed: scrolling away from 0 is reading
                    // older messages, and the item card then shrinks.
                    child: NotificationListener<ScrollUpdateNotification>(
                      onNotification: (n) {
                        final back = n.metrics.pixels > 240;
                        if (back != _readingBack) {
                          setState(() => _readingBack = back);
                        }
                        return false;
                      },
                      child: _MessagesList(
                        chatId: widget.chatId,
                        viewerRole: widget.role,
                        counterpart: counterpart,
                        onLongPress: (m) => _openMessageTools(conversation, m),
                      ),
                    ),
                  ),
                  if (blocked != ChatBlockState.none)
                    ChatBlockedBar(
                      state: blocked,
                      pair: pair,
                      isCustomer: isCustomer,
                      name: counterpart,
                    )
                  else ...[
                  if (_replyTo != null || _editing != null)
                    _DraftBar(
                      title: _editing != null
                          ? context.l10n.chatDraftEditing
                          : context.l10n.chatDraftReplying,
                      text: (_editing ?? _replyTo)!.text,
                      onCancel: _cancelDraft,
                    ),
                  if (_picture != null)
                    _PictureBar(
                      picture: _picture!,
                      onRemove: () => setState(() => _picture = null),
                    ),
                  _Composer(
                    controller: _controller,
                    sending: _sending || _preparing,
                    onPicture: _editing == null ? _choosePicture : null,
                    onSend: () => _send(conversation),
                  ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Whether this conversation's order or service request is not over yet
/// (isChatWorkOpen in the rules: a company's block leaves it open).
bool _isWorkOpen(WidgetRef ref, ChatConversation conversation) {
  if (conversation.isInquiry) return false;
  if (conversation.isOrderChat) {
    final status = ref
        .watch(orderStreamProvider(conversation.id))
        .asData
        ?.value
        ?.orderStatus;
    return status != null &&
        status != OrderStatus.completed &&
        status != OrderStatus.cancelled;
  }
  final status = ref
      .watch(serviceRequestStreamProvider(conversation.id))
      .asData
      ?.value
      ?.status;
  return status != null &&
      status != ServiceRequestStatus.rejected &&
      status != ServiceRequestStatus.completed &&
      status != ServiceRequestStatus.cancelled;
}

/// Opens the request or order this conversation is about. An order's company
/// side has no matching deep-link (only its own Orders tab), so it gets none,
/// and neither does a question asked before ordering (there is nothing yet).
class _DetailsButton extends StatelessWidget {
  const _DetailsButton({required this.conversation, required this.isCustomer});

  final ChatConversation conversation;
  final bool isCustomer;

  @override
  Widget build(BuildContext context) {
    if (conversation.isInquiry) return const SizedBox.shrink();
    if (conversation.isOrderChat) {
      if (!isCustomer) return const SizedBox.shrink();
      return Consumer(
        builder: (context, ref, _) {
          final order = ref
              .watch(orderStreamProvider(conversation.id))
              .asData
              ?.value;
          if (order == null) return const SizedBox.shrink();
          return IconButton(
            tooltip: context.l10n.orderViewDetails,
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OrderDetailsScreen(order: order),
              ),
            ),
          );
        },
      );
    }
    return IconButton(
      tooltip: context.l10n.serviceRequestViewDetails,
      icon: const Icon(Icons.info_outline),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceRequestDetailsScreen(
            requestId: conversation.id,
            asCompany: !isCustomer,
            showChatAction: false,
          ),
        ),
      ),
    );
  }
}

/// The status of the conversation's service request or order, kept in view;
/// a question asked before ordering says there is no order yet.
class _StatusBar extends ConsumerWidget {
  const _StatusBar({required this.conversation});

  final ChatConversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A general chat with the company is about nothing to report on.
    if (conversation.isCompanyChat) return const SizedBox.shrink();
    // A question before ordering has the item card (ChatItemCard) instead.
    if (conversation.isInquiry) return const SizedBox.shrink();
    if (conversation.isOrderChat) {
      final order = ref
          .watch(orderStreamProvider(conversation.id))
          .asData
          ?.value;
      if (order == null) return const SizedBox.shrink();
      return _Bar(
        icon: Icons.local_shipping_outlined,
        tone: order.orderStatus.tone,
        text: context.l10n.orderChatStatusLine(
          order.orderStatus.label(context.l10n),
        ),
      );
    }
    final request = ref
        .watch(serviceRequestStreamProvider(conversation.id))
        .asData
        ?.value;
    if (request == null) return const SizedBox.shrink();
    return _Bar(
      icon: Icons.assignment_outlined,
      tone: request.status.tone,
      text: context.l10n.serviceRequestStatusLine(
        request.status.label(context.l10n),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.icon, required this.tone, required this.text});

  final IconData icon;
  final AppTone tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: tone.background(context.colors),
      child: Row(
        children: [
          Icon(icon, size: 18, color: tone.accent(context.colors)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.captionStrong.copyWith(
                color: tone.foreground(context.colors),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesList extends ConsumerStatefulWidget {
  const _MessagesList({
    required this.chatId,
    required this.viewerRole,
    required this.counterpart,
    required this.onLongPress,
  });

  final String chatId;
  final ChatParticipantRole viewerRole;

  /// The other side's name, over the quotes of its messages.
  final String counterpart;
  final void Function(ChatMessage message) onLongPress;

  @override
  ConsumerState<_MessagesList> createState() => _MessagesListState();
}

class _MessagesListState extends ConsumerState<_MessagesList> {
  /// When this side last read the chat, as it was on opening (fixed then:
  /// what arrives while it is open needs no «رسائل جديدة» marker).
  DateTime? _readAtOpen;
  bool _readAtKnown = false;

  /// The first new message on opening (null: none); fixed once known.
  String? _dividerId;
  bool _dividerKnown = false;
  final _dividerKey = GlobalKey();

  String get chatId => widget.chatId;
  ChatParticipantRole get viewerRole => widget.viewerRole;

  @override
  Widget build(BuildContext context) {
    if (!_readAtKnown) {
      final conversation = ref
          .read(chatConversationProvider(chatId))
          .asData
          ?.value;
      if (conversation != null) {
        _readAtOpen = viewerRole == ChatParticipantRole.customer
            ? conversation.customerLastReadAt
            : conversation.companyLastReadAt;
        _readAtKnown = true;
      }
    }
    final messagesAsync = ref.watch(chatMessagesProvider(chatId));
    // The customer sees when the company has read their messages (✓✓).
    final companyReadAt = viewerRole == ChatParticipantRole.customer
        ? ref
              .watch(chatConversationProvider(chatId))
              .asData
              ?.value
              ?.companyLastReadAt
        : null;
    return messagesAsync.when(
      loading: () => const AppLoadingState(),
      error: (_, _) => AppErrorState(
        message: context.l10n.chatLoadFailed,
        onRetry: () => ref.invalidate(chatMessagesProvider(chatId)),
      ),
      data: (messages) {
        if (messages.isEmpty) {
          return AppEmptyState(
            icon: Icons.chat_bubble_outline,
            message: context.l10n.chatEmpty,
            expandVertically: true,
          );
        }
        if (!_dividerKnown && _readAtKnown) {
          _dividerKnown = true;
          _dividerId = chatFirstUnreadId([
            for (final m in messages)
              (
                id: m.id,
                mine: m.senderRole == viewerRole,
                createdAt: m.createdAt,
              ),
          ], _readAtOpen);
          // Open at the first new message rather than at the end.
          if (_dividerId != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final target = _dividerKey.currentContext;
              if (target != null && target.mounted) {
                Scrollable.ensureVisible(target, alignment: 0.1);
              }
            });
          }
        }
        // Newest at the bottom; the list is reversed so it opens there.
        final newestFirst = messages.reversed.toList();
        return JumpToLatest(
          items: [
            for (final m in messages)
              (id: m.id, mine: m.senderRole == viewerRole),
          ],
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s12,
              AppSpacing.s12,
              AppSpacing.s12,
              AppSpacing.s8,
            ),
            itemCount: newestFirst.length,
            // Builds further up, so the «رسائل جديدة» marker can be reached.
            scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
            itemBuilder: (context, index) {
              final message = newestFirst[index];
              final older = index + 1 < newestFirst.length
                  ? newestFirst[index + 1]
                  : null;
              final day = chatDayLabel(context, message.createdAt);
              final newDay =
                  older == null ||
                  chatDayLabel(context, older.createdAt) != day;
              final reply = message.replyTo;
              ChatMessage? quoted;
              if (reply != null) {
                for (final m in messages) {
                  if (m.id == reply.id) quoted = m;
                }
              }
              final bubble = MessageBubble(
                key: ValueKey('message-${message.id}'),
                message: message,
                isMine: message.senderRole == viewerRole,
                onLongPress: () => widget.onLongPress(message),
                quoteLabel: reply == null
                    ? null
                    : reply.senderRole == viewerRole
                    ? context.l10n.chatYou
                    : widget.counterpart,
                quotedDeleted: quoted?.deleted ?? false,
                // The name is shown once per run of messages from one side.
                showSender:
                    older == null || older.senderRole != message.senderRole,
                readByOther: viewerRole == ChatParticipantRole.customer
                    ? companyReadAt != null &&
                          !companyReadAt.isBefore(message.createdAt)
                    : null,
              );
              if (!newDay && message.id != _dividerId) return bubble;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (newDay) _DayChip(label: day),
                  if (message.id == _dividerId)
                    _NewMessagesLine(key: _dividerKey),
                  bubble,
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// The grey pill above a day's messages (the site's `.chat-day`).
class _DayChip extends StatelessWidget {
  const _DayChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Container(
        key: const ValueKey('chat-day'),
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: colors.bgSubtle,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            color: colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// The thin green «رسائل جديدة» line at the first message not seen yet.
class _NewMessagesLine extends StatelessWidget {
  const _NewMessagesLine({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1FA35C);
    final line = Expanded(child: Container(height: 1, color: green));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              context.l10n.chatNewMessages,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: green,
              ),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// The picture about to be sent, with ✕ (a caption may be typed below).
class _PictureBar extends StatelessWidget {
  const _PictureBar({required this.picture, required this.onRemove});

  final ChatImage picture;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-picture-bar'),
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: context.colors.bgSubtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              picture.bytes,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.chatPictureCaptionHint,
              style: AppTextStyles.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.chatDraftCancel,
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// Above the composer while answering or editing a message, with ✕.
class _DraftBar extends StatelessWidget {
  const _DraftBar({
    required this.title,
    required this.text,
    required this.onCancel,
  });

  final String title;
  final String text;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      key: const ValueKey('chat-draft-bar'),
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 4, 4),
      decoration: BoxDecoration(
        color: colors.bgSubtle,
        borderRadius: BorderRadius.circular(10),
        border: const BorderDirectional(
          start: BorderSide(color: Color(0xFF1FA35C), width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  ChatReply.excerpt(text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('chat-draft-cancel'),
            tooltip: context.l10n.chatDraftCancel,
            icon: const Icon(Icons.close, size: 18),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
    this.onPicture,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  /// Chooses a picture to send (none while editing a message).
  final VoidCallback? onPicture;

  @override
  Widget build(BuildContext context) {
    return AppBottomBar(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s12,
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (onPicture != null)
            IconButton(
              key: const ValueKey('chat-picture-button'),
              tooltip: context.l10n.chatPictureSend,
              onPressed: sending ? null : onPicture,
              icon: const Icon(Icons.photo_outlined),
            ),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              maxLength: ChatMessage.maxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: context.l10n.chatInputHint,
                counterText: '',
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s6),
          IconButton.filled(
            style: IconButton.styleFrom(
              foregroundColor: context.colors.onPrimary,
            ),
            tooltip: context.l10n.chatSend,
            onPressed: sending ? null : onSend,
            icon: sending ? const AppSpinner() : const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
