import 'batch.dart';
import 'reminder.dart';

/// Builds an urgency-first notification title for [reminder].
String formatReminderTitle(PlannedReminder reminder) {
  final lead = reminder.leadDaysBefore;
  if (reminder.dateSource == 'suggested') {
    if (lead == 0) return '${reminder.food} — suggested review today';
    if (lead == 1) return '${reminder.food} — suggested review tomorrow';
    if (lead == 7) return '${reminder.food} — suggested review in 1 week';
    if (lead == 14) return '${reminder.food} — suggested review in 2 weeks';
    return '${reminder.food} — suggested review in $lead days';
  }
  if (lead == 0 && reminder.printedTime != null) {
    return '${reminder.food} expires today at ${reminder.printedTime}';
  }
  if (lead == 0) return '${reminder.food} expires today';
  if (lead == 1) return '${reminder.food} expires tomorrow';
  if (lead == 7) return '${reminder.food} expires in 1 week';
  if (lead == 14) return '${reminder.food} expires in 2 weeks';
  return '${reminder.food} expires in $lead days';
}

/// Builds an informative notification body distinguishing multiple batches
/// by remaining quantity, storage location, and recorded date.
String formatReminderBody(PlannedReminder reminder) {
  final qty = '${quantityLabel(reminder.remaining, reminder.unit)} left';
  final dateText = reminder.dateSource == 'suggested'
      ? 'Suggested date (guidance): ${reminder.printedDate}'
      : 'Expiry date: ${reminder.printedDate}';
  return '$qty · ${reminder.storage} · $dateText';
}
