import 'batch.dart';
import 'guidance/resolve_effective_date.dart';

/// How often an active batch triggers notifications inside its lead window.
enum ReminderFrequency {
  daily,
  startAndExpiry,
  leadOnly;

  static ReminderFrequency fromName(String? raw) =>
      ReminderFrequency.values.firstWhere(
        (value) => value.name == raw,
        orElse: () => ReminderFrequency.daily,
      );

  String get label => switch (this) {
    ReminderFrequency.daily => 'Every day until expiry',
    ReminderFrequency.startAndExpiry => 'Start of window + expiry day',
    ReminderFrequency.leadOnly => 'Only once, before expiry',
  };
}

class ReminderSettings {
  static const allowedLeadDays = [1, 3, 7, 14];

  ReminderSettings({
    this.enabled = false,
    this.hour = 9,
    this.minute = 0,
    this.leadDays = 3,
    this.frequency = ReminderFrequency.daily,
  }) {
    if (hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59 ||
        !allowedLeadDays.contains(leadDays)) {
      throw ArgumentError(
        'Choose a valid time and a 1-day, 3-day, 1-week, or 2-week lead window.',
      );
    }
  }
  final bool enabled;
  final int hour;
  final int minute;
  final int leadDays;
  final ReminderFrequency frequency;
}

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.batchId,
    required this.food,
    required this.printedDate,
    required this.at,
    this.dateSource = 'printed',
    this.leadDaysBefore = 0,
    this.remaining = 0,
    this.unit = 'pieces',
    this.storage = 'Pantry',
    this.printedTime,
  });
  final int id;
  final int batchId;
  final String food;
  final String printedDate;
  final DateTime at;
  final String dateSource;
  final int leadDaysBefore;
  final double remaining;
  final String unit;
  final String storage;
  final String? printedTime;
}

/// Produce future one-off alerts, not repeating alarms that outlive a batch.
///
/// Uses each active batch's effective date (expiry date first, falling back to
/// a confirmed calculated guidance suggested date).
/// When an effective expiry date has a [BatchDraft.printedTime], the expiry-day
/// alert (`lead == 0`) fires at that exact time; lead-day alerts always use
/// [ReminderSettings.hour] and [ReminderSettings.minute].
List<PlannedReminder> planReminders(
  List<InventoryBatch> batches,
  ReminderSettings settings,
  DateTime now,
) {
  final leadOffsets = switch (settings.frequency) {
    ReminderFrequency.daily => [for (var d = 0; d <= settings.leadDays; d++) d],
    ReminderFrequency.startAndExpiry => {settings.leadDays, 0}.toList(),
    ReminderFrequency.leadOnly => [settings.leadDays],
  };

  final plan = <PlannedReminder>[];
  for (final batch in batches) {
    if (batch.depleted) continue;
    final effective = resolveEffectiveDate(batch.draft);
    if (effective.date == null) continue;
    final date = DateTime.parse(effective.date!);
    final printedTime = effective.time;

    for (final lead in leadOffsets) {
      // For the expiry day (lead==0) use the printed time when available;
      // for lead days always use the user's chosen reminder time.
      var alertHour = settings.hour;
      var alertMinute = settings.minute;
      if (lead == 0 && printedTime != null) {
        final parts = printedTime.split(':');
        final h = parts.length == 2 ? int.tryParse(parts[0]) : null;
        final m = parts.length == 2 ? int.tryParse(parts[1]) : null;
        if (h != null && m != null) {
          alertHour = h;
          alertMinute = m;
        }
      }

      // Construct local calendar dates rather than subtracting 24-hour periods.
      final at = DateTime(
        date.year,
        date.month,
        date.day - lead,
        alertHour,
        alertMinute,
      );
      final id = batch.id * 16 + lead;
      if (at.isAfter(now) && id < 2147483000) {
        plan.add(
          PlannedReminder(
            id: id,
            batchId: batch.id,
            food: batch.draft.name,
            printedDate: effective.date!,
            at: at,
            dateSource: effective.source.name,
            leadDaysBefore: lead,
            remaining: batch.remaining,
            unit: batch.draft.unit,
            storage: batch.draft.storage,
            printedTime: printedTime,
          ),
        );
      }
    }
  }
  plan.sort((a, b) {
    final time = a.at.compareTo(b.at);
    return time != 0 ? time : a.id.compareTo(b.id);
  });
  return plan;
}
