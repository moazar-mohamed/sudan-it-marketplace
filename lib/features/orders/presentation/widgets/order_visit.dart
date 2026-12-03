import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/error_messages.dart';
import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chats/domain/entities/chat_conversation.dart';
import '../../../chats/presentation/chat_providers.dart';
import '../../../customer_dashboard/presentation/site/site_detail_parts.dart';
import '../../../customer_dashboard/presentation/site/site_orders.dart';
import '../../../job_chat/domain/job_chat.dart';
import '../../../job_chat/presentation/job_chat_providers.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/visit_slot.dart';
import '../orders_providers.dart';

String visitPeriodLabel(AppLocalizations l10n, VisitPeriod period) =>
    switch (period) {
      VisitPeriod.morning => l10n.visitMorning,
      VisitPeriod.afternoon => l10n.visitAfternoon,
      VisitPeriod.evening => l10n.visitEvening,
    };

/// «الأحد 1 ديسمبر، صباحًا» in [l10n]'s language.
String visitLabel(AppLocalizations l10n, VisitSlot slot) {
  final day = DateFormat('EEEE d MMMM', l10n.localeName).format(slot.date);
  return l10n.visitLabel(day, visitPeriodLabel(l10n, slot.period));
}

final orderVisitActionsProvider = Provider<OrderVisitActions>(
  (ref) => OrderVisitActions(ref),
);

/// The customer suggests a time; the company fixes it and tells the customer
/// (in the order's chat) and the technician (in the job's chat): both reach
/// their phones as messages. Methods return null on success, or a message.
class OrderVisitActions {
  OrderVisitActions(this._ref);

  final Ref _ref;

  Future<String?> suggest(OrderEntity order, VisitSlot slot) => _guard(
    () => _ref
        .read(ordersRepositoryProvider)
        .suggestVisit(orderId: order.id, slot: slot),
  );

  Future<String?> fix(OrderEntity order, VisitSlot slot) => _guard(() async {
    final moved = order.visit != null;
    await _ref
        .read(ordersRepositoryProvider)
        .setVisit(orderId: order.id, slot: slot);
    final l10n = _ref.read(appLocalizationsProvider);
    final label = visitLabel(l10n, slot);
    final me = _ref.read(currentUserIdProvider);
    if (me == null) return;
    try {
      await _ref
          .read(chatsRepositoryProvider)
          .sendMessage(
            chatId: order.id,
            senderId: me,
            senderRole: ChatParticipantRole.company,
            senderName: order.companyName,
            text: moved
                ? l10n.visitMovedCustomerChat(label)
                : l10n.visitFixedCustomerChat(label),
          );
    } catch (_) {}
    final technicianId = order.technicianId;
    if (technicianId == null || technicianId.isEmpty) return;
    try {
      final store = _ref.read(jobChatStoreProvider);
      final existing = await store.watchChat(order.id).first != null;
      await store.send(
        orderId: order.id,
        companyId: order.companyId,
        technicianId: technicianId,
        technicianName: order.technicianName ?? '',
        productName: order.productName,
        senderId: me,
        senderRole: JobChatRole.company,
        senderName: order.companyName,
        text: moved
            ? l10n.visitMovedTechnicianChat(label)
            : l10n.visitFixedTechnicianChat(label),
        existing: existing,
      );
    } catch (_) {}
  });

  Future<String?> _guard(Future<void> Function() run) async {
    try {
      await run();
      return null;
    } catch (error) {
      return localizedErrorMessage(_ref.read(appLocalizationsProvider), error);
    }
  }
}

/// A day (from tomorrow) and a part of it; null when dismissed.
Future<VisitSlot?> showVisitPicker(
  BuildContext context, {
  required String title,
  VisitSlot? initial,
}) => showModalBottomSheet<VisitSlot>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _VisitPickerSheet(title: title, initial: initial),
);

class _VisitPickerSheet extends StatefulWidget {
  const _VisitPickerSheet({required this.title, this.initial});

  final String title;
  final VisitSlot? initial;

  @override
  State<_VisitPickerSheet> createState() => _VisitPickerSheetState();
}

class _VisitPickerSheetState extends State<_VisitPickerSheet> {
  late DateTime? _date = widget.initial?.date;
  late VisitPeriod _period = widget.initial?.period ?? VisitPeriod.morning;

  Future<void> _pickDay() async {
    final first = firstVisitDay();
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: first.add(const Duration(days: 120)),
      initialDate: _date != null && !_date!.isBefore(first) ? _date! : first,
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = _date;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppTextStyles.h2),
            const SizedBox(height: 16),
            AppButton.outlined(
              key: const ValueKey('visit-day'),
              expand: true,
              icon: Icons.calendar_month_outlined,
              label: date == null
                  ? l10n.visitPickDay
                  : DateFormat('EEEE d MMMM', l10n.localeName).format(date),
              onPressed: _pickDay,
            ),
            const SizedBox(height: 12),
            SiteSegment<VisitPeriod>(
              key: const ValueKey('visit-period'),
              value: _period,
              options: [
                for (final p in VisitPeriod.values)
                  (p, visitPeriodLabel(l10n, p), null),
              ],
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 16),
            AppButton(
              key: const ValueKey('visit-save'),
              expand: true,
              label: l10n.visitConfirm,
              onPressed: date == null
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop(VisitSlot(date: date, period: _period)),
            ),
          ],
        ),
      ),
    );
  }
}

/// On the customer's installation order: the time the company fixed, or the
/// customer's suggestion, which they can make or change until it is fixed.
class CustomerVisitCard extends ConsumerStatefulWidget {
  const CustomerVisitCard({super.key, required this.order});

  final OrderEntity order;

  @override
  ConsumerState<CustomerVisitCard> createState() => _CustomerVisitCardState();
}

class _CustomerVisitCardState extends ConsumerState<CustomerVisitCard> {
  bool _busy = false;

  Future<void> _suggest() async {
    final l10n = context.l10n;
    final slot = await showVisitPicker(
      context,
      title: l10n.visitSuggestTitle,
      initial: widget.order.preferredVisit,
    );
    if (slot == null || !mounted) return;
    setState(() => _busy = true);
    final error = await ref
        .read(orderVisitActionsProvider)
        .suggest(widget.order, slot);
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(
      context,
      error ?? l10n.visitSuggestSent,
      tone: error == null ? AppTone.success : AppTone.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (!order.installationSelected || order.isCancelled) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final colors = context.colors;
    final visit = order.visit;
    final suggested = order.preferredVisit;
    return SiteSection(
      key: const ValueKey('customer-visit'),
      title: l10n.visitTitle,
      children: [
        if (visit != null)
          Row(
            children: [
              Icon(Icons.event_available_outlined, color: colors.successText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  visitLabel(l10n, visit),
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: colors.successText,
                  ),
                ),
              ),
            ],
          )
        else
          Text(
            suggested != null
                ? l10n.visitSuggestedWaiting(visitLabel(l10n, suggested))
                : l10n.visitNone,
            style: AppTextStyles.body.copyWith(color: colors.textSecondary),
          ),
        if (order.canSuggestVisit) ...[
          const SizedBox(height: 10),
          AppButton.outlined(
            key: const ValueKey('customer-visit-suggest'),
            expand: true,
            icon: Icons.schedule_outlined,
            loading: _busy,
            label: suggested != null
                ? l10n.visitChangeSuggestion
                : l10n.visitSuggestButton,
            onPressed: _busy ? null : _suggest,
          ),
        ],
      ],
    );
  }
}

/// In the company's technician card: the customer's suggestion and the time
/// the company fixes (or moves).
class CompanyVisitRow extends ConsumerStatefulWidget {
  const CompanyVisitRow({super.key, required this.order});

  final OrderEntity order;

  @override
  ConsumerState<CompanyVisitRow> createState() => _CompanyVisitRowState();
}

class _CompanyVisitRowState extends ConsumerState<CompanyVisitRow> {
  bool _busy = false;

  Future<void> _fix() async {
    final l10n = context.l10n;
    final order = widget.order;
    final slot = await showVisitPicker(
      context,
      title: order.visit == null ? l10n.visitFix : l10n.visitMove,
      initial: order.visit ?? order.preferredVisit,
    );
    if (slot == null || !mounted || slot == order.visit) return;
    setState(() => _busy = true);
    final error = await ref.read(orderVisitActionsProvider).fix(order, slot);
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(
      context,
      error ?? l10n.visitFixedDone,
      tone: error == null ? AppTone.success : AppTone.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    if (!order.installationSelected) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      key: const ValueKey('company-visit'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(l10n.visitTitle, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 4),
        Text(
          order.visit != null
              ? visitLabel(l10n, order.visit!)
              : l10n.visitNotFixed,
          style: AppTextStyles.body.copyWith(
            color: order.visit != null
                ? colors.successText
                : colors.warningText,
          ),
        ),
        if (order.preferredVisit != null)
          Text(
            l10n.visitCustomerSuggested(
              visitLabel(l10n, order.preferredVisit!),
            ),
            style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
          ),
        if (order.canSetVisit) ...[
          const SizedBox(height: 8),
          AppButton.outlined(
            key: const ValueKey('company-visit-fix'),
            expand: true,
            icon: Icons.event_outlined,
            loading: _busy,
            label: order.visit == null ? l10n.visitFix : l10n.visitMove,
            onPressed: _busy ? null : _fix,
          ),
        ],
      ],
    );
  }
}
