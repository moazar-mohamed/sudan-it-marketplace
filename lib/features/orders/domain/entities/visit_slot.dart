/// The technician's visit for an installation (2026-11-28): a day and a part
/// of it. The customer may suggest one (an order's `preferredVisit`); the
/// company fixes the real one (`visit`). Stored as
/// `{date: '2026-12-01', period: 'morning'}`, which firestore.rules accepts.
enum VisitPeriod {
  morning,
  afternoon,
  evening;

  static VisitPeriod? fromValue(Object? value) {
    for (final period in values) {
      if (period.name == value) return period;
    }
    return null;
  }
}

class VisitSlot {
  const VisitSlot({required this.date, required this.period});

  /// The day only (its time is midnight, local).
  final DateTime date;
  final VisitPeriod period;

  static final _iso = RegExp(r'^20\d{2}-[01]\d-[0-3]\d$');

  /// A stored slot, or null when there is none (or it is not one).
  static VisitSlot? fromMap(Object? value) {
    if (value is! Map) return null;
    final date = value['date'];
    final period = VisitPeriod.fromValue(value['period']);
    if (date is! String || !_iso.hasMatch(date) || period == null) return null;
    final parts = date.split('-').map(int.parse).toList();
    return VisitSlot(
      date: DateTime(parts[0], parts[1], parts[2]),
      period: period,
    );
  }

  /// '2026-12-01'.
  String get isoDate =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Map<String, String> toMap() => {'date': isoDate, 'period': period.name};

  @override
  bool operator ==(Object other) =>
      other is VisitSlot && other.isoDate == isoDate && other.period == period;

  @override
  int get hashCode => Object.hash(isoDate, period);
}

/// The first day a visit can be asked for: tomorrow.
DateTime firstVisitDay([DateTime? now]) {
  final today = now ?? DateTime.now();
  return DateTime(today.year, today.month, today.day + 1);
}

/// Earlier visits first; one without a fixed time after every one with a
/// time (0 when both have none).
int compareVisits(VisitSlot? a, VisitSlot? b) {
  if (a != null && b != null) {
    final byDay = a.date.compareTo(b.date);
    return byDay != 0 ? byDay : a.period.index.compareTo(b.period.index);
  }
  if (a != null) return -1;
  if (b != null) return 1;
  return 0;
}
