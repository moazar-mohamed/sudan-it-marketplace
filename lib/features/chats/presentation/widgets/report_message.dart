import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../reports/domain/report.dart';
import '../../../reports/presentation/reports_providers.dart';
import '../../domain/entities/chat_message.dart';

/// Reports the other side's message to the platform team: a reason and a
/// note. The report carries the text as it is now; the sender follows it in
/// «بلاغاتي». [senderRole] is who wrote it: customer, company or technician.
Future<void> reportChatMessage(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  required String messageId,
  required String text,
  required String senderRole,
  required String otherName,
}) async {
  final l10n = context.l10n;
  final note = TextEditingController();
  var reason = ReportReason.chatAbuse;
  final send = await showDialog<bool>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, setInner) => AlertDialog(
        title: Text(l10n.chatReportTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                ChatReply.excerpt(text),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in ReportReason.chatReasons)
                    ChoiceChip(
                      key: ValueKey('report-reason-${r.value}'),
                      label: Text(switch (r) {
                        ReportReason.chatAbuse => l10n.chatReportAbuse,
                        ReportReason.chatFraud => l10n.chatReportFraud,
                        ReportReason.chatSpam => l10n.chatReportSpam,
                        _ => l10n.reportReasonOther,
                      }),
                      selected: reason == r,
                      onSelected: (_) => setInner(() => reason = r),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                maxLines: 3,
                maxLength: 2000,
                decoration: InputDecoration(
                  hintText: l10n.chatReportNoteHint,
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.chatDraftCancel),
          ),
          FilledButton(
            key: const ValueKey('report-send'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.chatReportSend),
          ),
        ],
      ),
    ),
  );
  final details = note.text.trim();
  note.dispose();
  if (send != true || !context.mounted) return;
  final error = await ref
      .read(reportActionsProvider)
      .submit(
        ReportDraft(
          reason: reason,
          subject: l10n.chatReportSubject(otherName),
          details: details.isEmpty ? l10n.chatReportDefaultDetails : details,
          chatRef: ReportChatRef(
            chatId: chatId,
            messageId: messageId,
            text: text,
            senderRole: senderRole,
          ),
        ),
      );
  if (!context.mounted) return;
  showAppSnackBar(
    context,
    error ?? l10n.chatReportSent,
    tone: error == null ? AppTone.success : AppTone.error,
  );
}
