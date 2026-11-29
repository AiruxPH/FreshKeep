import 'package:flutter/material.dart';

import '../domain/date_status.dart';
import '../domain/format_remaining_duration.dart';
import '../domain/guidance/guidance_selection.dart';
import 'local_day_scope.dart';

class BatchDateLabel extends StatelessWidget {
  const BatchDateLabel({
    super.key,
    required this.printedDate,
    this.printedTime,
    this.guidance,
  });
  final String? printedDate;

  /// Optional expiry time ("HH:mm"). When set, enables the hours-left
  /// countdown chip and refines the status within the same calendar day.
  final String? printedTime;

  /// Optional calculated storage-guidance dates. Only used when [printedDate]
  /// is null; printed packaging dates always take priority.
  final BatchGuidance? guidance;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = LocalDayScope.of(context);
    final effectiveDate = printedDate ?? guidance?.suggestedDate;
    final effectiveTime = printedDate != null ? printedTime : null;
    final isSuggested = printedDate == null && guidance != null;
    final status = dateStatus(effectiveDate, now, time: effectiveTime);
    final (icon, background, foreground) = switch (status) {
      DateStatus.later => (
        Icons.event_outlined,
        isDark ? const Color(0xFF21354A) : const Color(0xFFE8EFF7),
        isDark ? const Color(0xFF9AC5F4) : const Color(0xFF294B70),
      ),
      DateStatus.soon => (
        Icons.schedule,
        isDark ? const Color(0xFF473712) : const Color(0xFFFFEFCB),
        isDark ? const Color(0xFFFFD98A) : const Color(0xFF674B00),
      ),
      DateStatus.hoursLeft => (
        Icons.timer_outlined,
        isDark ? const Color(0xFF4F2F12) : const Color(0xFFFFE0B2),
        isDark ? const Color(0xFFFFC58A) : const Color(0xFF7A3D00),
      ),
      DateStatus.today => (
        Icons.today,
        isDark ? const Color(0xFF4D2B12) : const Color(0xFFFFDFBE),
        isDark ? const Color(0xFFFFBD85) : const Color(0xFF743700),
      ),
      DateStatus.past => (
        Icons.event_busy,
        isDark ? const Color(0xFF4A2020) : const Color(0xFFF8DFDF),
        isDark ? const Color(0xFFFFB4AB) : const Color(0xFF822D2D),
      ),
      DateStatus.unknown => (
        Icons.help_outline,
        isDark ? const Color(0xFF313633) : const Color(0xFFEAEAEA),
        isDark ? const Color(0xFFC8CECA) : const Color(0xFF424242),
      ),
    };

    final chipLabel = formatRemainingDuration(
      effectiveDate,
      now,
      time: effectiveTime,
    );

    // Show full datetime when time is present, otherwise date or suggested window.
    final String? dateDisplay;
    if (printedDate != null) {
      dateDisplay = printedTime != null
          ? 'Expiry date · $printedDate $printedTime'
          : 'Expiry date · $printedDate';
    } else if (guidance != null) {
      dateDisplay = guidance!.hasRange
          ? 'Suggested date · ${guidance!.suggestedDate} (to ${guidance!.suggestedEndDate})'
          : 'Suggested date · ${guidance!.suggestedDate}';
    } else {
      dateDisplay = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dateDisplay != null) Text(dateDisplay),
        Tooltip(
          triggerMode: TooltipTriggerMode.tap,
          message: status == DateStatus.unknown
              ? 'No expiry date was entered. Unknown does not mean fresh or spoiled.'
              : isSuggested
              ? 'Calculated from saved storage guidance (${guidance!.anchorEvent} ${guidance!.anchorDate}). This is not a printed date or freshness guarantee. Passing it does not record waste.'
              : status == DateStatus.hoursLeft
              ? 'The expiry time recorded on the packaging. This label describes the recorded expiry time, not freshness.'
              : 'Compared with today on your device. This label describes the recorded expiry date, not freshness. Passing it does not record waste.',
          child: Chip(
            avatar: Icon(icon, size: 18, color: foreground),
            label: Text(chipLabel, style: TextStyle(color: foreground)),
            backgroundColor: background,
            side: BorderSide.none,
          ),
        ),
      ],
    );
  }
}
