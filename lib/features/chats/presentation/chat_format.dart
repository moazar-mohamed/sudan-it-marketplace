import 'package:flutter/widgets.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../customer_dashboard/presentation/site/site_detail_parts.dart'
    show siteLongDate;
import '../domain/entities/chat_conversation.dart';

/// What a conversation is about, as its header and list entry show it: a
/// question asked before ordering says so ("Question: Router"), so it is not
/// mistaken for the conversation of an order of the same product.
/// The customer's general chat with the company has none (empty).
String chatSubject(BuildContext context, ChatConversation conversation) =>
    conversation.isCompanyChat
        ? ''
        : conversation.isInquiry
        ? context.l10n.chatInquirySubject(conversation.subjectLabel)
        : conversation.subjectLabel;

/// "14:05" for today, "Yesterday 14:05", otherwise "2026-09-21 14:05"
/// (local time), in the active language.
String formatChatTime(BuildContext context, DateTime value, {DateTime? now}) {
  final local = value.toLocal();
  final today = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final time = '${two(local.hour)}:${two(local.minute)}';
  final day = DateTime(local.year, local.month, local.day);
  final todayDay = DateTime(today.year, today.month, today.day);
  final difference = todayDay.difference(day).inDays;
  if (difference == 0) return time;
  if (difference == 1) return context.l10n.chatYesterdayAt(time);
  return '${local.year}-${two(local.month)}-${two(local.day)} $time';
}

/// The separator above a day's messages: «اليوم», «أمس», or the date.
String chatDayLabel(BuildContext context, DateTime value, {DateTime? now}) {
  final local = value.toLocal();
  final today = now ?? DateTime.now();
  final day = DateTime(local.year, local.month, local.day);
  final todayDay = DateTime(today.year, today.month, today.day);
  final difference = todayDay.difference(day).inDays;
  if (difference == 0) return context.l10n.chatToday;
  if (difference == 1) return context.l10n.chatYesterday;
  return siteLongDate(context, local);
}

/// The first message [viewer] had not seen when the chat opened: the other
/// side's, after [lastReadAt]. Null when there is none.
String? chatFirstUnreadId(
  List<({String id, bool mine, DateTime createdAt})> messages,
  DateTime? lastReadAt,
) {
  for (final m in messages) {
    if (!m.mine && (lastReadAt == null || m.createdAt.isAfter(lastReadAt))) {
      return m.id;
    }
  }
  return null;
}
