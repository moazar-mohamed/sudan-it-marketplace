/// Why a person is reporting. The value is what firestore.rules accepts and
/// what the Platform Admin panel shows.
enum ReportReason {
  orderProblem('order_problem'),
  payment('payment'),
  companyConduct('company_conduct'),
  productIssue('product_issue'),
  appProblem('app_problem'),
  other('other'),

  // A chat message reported from its conversation (only with a chatRef).
  chatAbuse('chat_abuse'),
  chatFraud('chat_fraud'),
  chatSpam('chat_spam'),
  chatOther('chat_other');

  const ReportReason(this.value);

  final String value;

  /// The reasons of a reported chat message.
  static const chatReasons = [chatAbuse, chatFraud, chatSpam, chatOther];

  /// The reasons the report form offers.
  static List<ReportReason> get formReasons =>
      [for (final r in values) if (!chatReasons.contains(r)) r];

  static ReportReason fromValue(String? value) {
    for (final reason in values) {
      if (reason.value == value) return reason;
    }
    return ReportReason.other;
  }
}

/// Where a report stands; only Platform Admin changes it.
enum ReportStatus {
  newReport('new'),
  inProgress('in_progress'),
  closed('closed');

  const ReportStatus(this.value);

  final String value;

  static ReportStatus fromValue(String? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return ReportStatus.newReport;
  }
}

/// What the person fills in on the report form.
class ReportDraft {
  const ReportDraft({
    required this.reason,
    required this.subject,
    required this.details,
    this.orderRef = '',
    this.chatRef,
  });

  final ReportReason reason;
  final String subject;
  final String details;

  /// The order the report is about, as the person typed it (optional).
  final String orderRef;

  /// The chat message the report is about, its text copied as it is now.
  final ReportChatRef? chatRef;
}

/// A reported chat message: which one, its text and who wrote it.
class ReportChatRef {
  const ReportChatRef({
    required this.chatId,
    required this.messageId,
    required this.text,
    required this.senderRole,
  });

  final String chatId;
  final String messageId;
  final String text;

  /// 'customer', 'company' or 'technician'.
  final String senderRole;
}

/// One report as it is stored in `reports/{id}`.
class Report {
  const Report({
    required this.id,
    required this.reporterId,
    required this.reporterRole,
    required this.reporterName,
    required this.reporterEmail,
    required this.reason,
    required this.subject,
    required this.details,
    required this.status,
    required this.resolution,
    required this.createdAt,
    required this.updatedAt,
    this.companyId,
    this.orderRef = '',
  });

  final String id;
  final String reporterId;

  /// `customer`, `company_admin` or `technician`.
  final String reporterRole;
  final String reporterName;
  final String reporterEmail;
  final ReportReason reason;
  final String subject;
  final String details;
  final ReportStatus status;

  /// What Platform Admin wrote back; empty until they do.
  final String resolution;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Set when the sender is a company admin or technician.
  final String? companyId;
  final String orderRef;

  bool get hasReply => resolution.trim().isNotEmpty;
}

/// Longest texts the rules accept.
const int reportSubjectMax = 120;
const int reportDetailsMax = 2000;
const int reportOrderRefMax = 40;
