import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/error_messages.dart';
import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../chats/domain/entities/chat_conversation.dart';
import '../../../chats/presentation/chat_providers.dart';
import '../../../company_admin/presentation/company_admin_actions.dart';
import '../../../customer_dashboard/presentation/site/site_detail_parts.dart';
import '../../domain/entities/order_entity.dart';
import '../orders_providers.dart';

final orderCancelRequestActionsProvider = Provider<OrderCancelRequestActions>(
  (ref) => OrderCancelRequestActions(ref),
);

/// The customer asks the company to cancel a paid order; the company accepts
/// (the order is cancelled, stock goes back, the money is returned outside the
/// app) or declines with a reason. Each step also goes into the order's chat,
/// so the other side hears about it at once. Methods return null on success,
/// or a message for the person.
class OrderCancelRequestActions {
  OrderCancelRequestActions(this._ref);

  final Ref _ref;

  Future<String?> request(OrderEntity order, String note) => _guard(() async {
    final reason = note.trim();
    await _ref
        .read(ordersRepositoryProvider)
        .requestCancel(orderId: order.id, note: reason);
    await _chat(
      order,
      ChatParticipantRole.customer,
      order.customerName,
      _ref.read(appLocalizationsProvider).orderCancelRequestChat(reason),
    );
  });

  Future<String?> accept(OrderEntity order) async {
    final error = await _ref
        .read(companyAdminActionsProvider)
        .cancelOrder(order, reason: OrderCancelReason.customerRequest);
    if (error == null) {
      await _chat(
        order,
        ChatParticipantRole.company,
        order.companyName,
        _ref
            .read(appLocalizationsProvider)
            .orderCancelRequestAcceptedChat(order.shortId),
      );
    }
    return error;
  }

  Future<String?> decline(OrderEntity order, String reply) => _guard(() async {
    final text = reply.trim();
    await _ref
        .read(ordersRepositoryProvider)
        .declineCancelRequest(orderId: order.id, reply: text);
    await _chat(
      order,
      ChatParticipantRole.company,
      order.companyName,
      _ref.read(appLocalizationsProvider).orderCancelRequestDeclinedChat(text),
    );
  });

  Future<String?> _guard(Future<void> Function() run) async {
    try {
      await run();
      return null;
    } catch (error) {
      return localizedErrorMessage(_ref.read(appLocalizationsProvider), error);
    }
  }

  /// Best effort: an order older than conversations may have none.
  Future<void> _chat(
    OrderEntity order,
    ChatParticipantRole role,
    String senderName,
    String text,
  ) async {
    final me = _ref.read(currentUserIdProvider);
    if (me == null) return;
    try {
      await _ref
          .read(chatsRepositoryProvider)
          .sendMessage(
            chatId: order.id,
            senderId: me,
            senderRole: role,
            senderName: senderName,
            text: text,
          );
    } catch (_) {}
  }
}

/// Asks for a short text (a reason) in a dialog; null when dismissed.
Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String hint,
  required String send,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(title: title, hint: hint, send: send),
);

/// Owns its text box, so it lives exactly as long as the dialog (closing
/// animation included).
class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.hint,
    required this.send,
  });

  final String title;
  final String hint;
  final String send;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('cancel-request-text'),
        controller: _controller,
        maxLines: 3,
        maxLength: 300,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.chatDraftCancel),
        ),
        FilledButton(
          key: const ValueKey('cancel-request-send'),
          onPressed: _controller.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _controller.text.trim()),
          child: Text(widget.send),
        ),
      ],
    );
  }
}

/// On the customer's order: ask to cancel, or see where the request stands.
class CustomerCancelRequestCard extends ConsumerStatefulWidget {
  const CustomerCancelRequestCard({super.key, required this.order});

  final OrderEntity order;

  @override
  ConsumerState<CustomerCancelRequestCard> createState() =>
      _CustomerCancelRequestCardState();
}

class _CustomerCancelRequestCardState
    extends ConsumerState<CustomerCancelRequestCard> {
  bool _busy = false;

  Future<void> _ask() async {
    final l10n = context.l10n;
    final note = await _askText(
      context,
      title: l10n.orderCancelRequestTitle,
      hint: l10n.orderCancelRequestHint,
      send: l10n.orderCancelRequestSend,
    );
    if (note == null || !mounted) return;
    setState(() => _busy = true);
    final error = await ref
        .read(orderCancelRequestActionsProvider)
        .request(widget.order, note);
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(
      context,
      error ?? l10n.orderCancelRequestSent,
      tone: error == null ? AppTone.success : AppTone.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (order.orderStatus != OrderStatus.processing) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final colors = context.colors;
    return SiteSection(
      key: const ValueKey('customer-cancel-request'),
      title: l10n.orderCancelRequestSection,
      children: [
        if (order.hasPendingCancelRequest)
          _Note(
            tone: AppTone.warning,
            title: l10n.orderCancelRequestPending,
            body: l10n.orderCancelRequestReason(order.cancelRequestNote ?? ''),
          )
        else ...[
          if (order.cancelRequestStatus == 'declined')
            _Note(
              tone: AppTone.error,
              title: l10n.orderCancelRequestDeclined,
              body: l10n.orderCancelRequestReply(
                order.cancelRequestReply ?? '',
              ),
            ),
          if (order.canRequestCancel) ...[
            Text(
              l10n.orderCancelRequestExplain,
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            AppButton.destructiveOutlined(
              key: const ValueKey('customer-cancel-request-button'),
              expand: true,
              icon: Icons.cancel_outlined,
              label: l10n.orderCancelRequestButton,
              loading: _busy,
              onPressed: _busy ? null : _ask,
            ),
          ],
        ],
      ],
    );
  }
}

/// On the company's order: the customer's waiting request, to accept or
/// decline.
class CompanyCancelRequestCard extends ConsumerStatefulWidget {
  const CompanyCancelRequestCard({super.key, required this.order});

  final OrderEntity order;

  @override
  ConsumerState<CompanyCancelRequestCard> createState() =>
      _CompanyCancelRequestCardState();
}

class _CompanyCancelRequestCardState
    extends ConsumerState<CompanyCancelRequestCard> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() action, String done) async {
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(
      context,
      error ?? done,
      tone: error == null ? AppTone.success : AppTone.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (order.orderStatus != OrderStatus.processing ||
        !order.hasPendingCancelRequest) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final actions = ref.read(orderCancelRequestActionsProvider);
    return Padding(
      key: const ValueKey('company-cancel-request'),
      padding: const EdgeInsets.only(bottom: 12),
      child: _Note(
        tone: AppTone.warning,
        title: l10n.orderCancelRequestFromCustomer,
        body: l10n.orderCancelRequestReason(order.cancelRequestNote ?? ''),
        footer: Row(
          children: [
            Expanded(
              child: AppButton(
                key: const ValueKey('cancel-request-accept'),
                label: l10n.orderCancelRequestAccept,
                loading: _busy,
                onPressed: _busy
                    ? null
                    : () async {
                        final ok = await showConfirmationDialog(
                          context,
                          title: l10n.orderCancelRequestAccept,
                          body: l10n.orderCancelRequestAcceptBody,
                          confirmLabel: l10n.orderCancelRequestAccept,
                          cancelLabel: l10n.chatDraftCancel,
                          destructive: true,
                        );
                        if (ok) {
                          await _run(
                            () => actions.accept(order),
                            l10n.orderCancelRequestAccepted,
                          );
                        }
                      },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                key: const ValueKey('cancel-request-decline'),
                variant: AppButtonVariant.outlined,
                label: l10n.orderCancelRequestDecline,
                onPressed: _busy
                    ? null
                    : () async {
                        final reply = await _askText(
                          context,
                          title: l10n.orderCancelRequestDecline,
                          hint: l10n.orderCancelRequestDeclineHint,
                          send: l10n.orderCancelRequestDecline,
                        );
                        if (reply == null || !mounted) return;
                        await _run(
                          () => actions.decline(order, reply),
                          l10n.orderCancelRequestDeclineSent,
                        );
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.tone,
    required this.title,
    required this.body,
    this.footer,
  });

  final AppTone tone;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      AppTone.error => (colors.errorSubtle, colors.errorText),
      _ => (colors.warningSubtle, colors.warningText),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyStrong.copyWith(color: foreground),
          ),
          if (body.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(body, style: AppTextStyles.body.copyWith(color: foreground)),
          ],
          if (footer != null) ...[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}
