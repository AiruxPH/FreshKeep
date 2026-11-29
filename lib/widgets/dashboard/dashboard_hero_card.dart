import 'package:flutter/material.dart';

import '../../domain/dashboard_summary.dart';
import '../../domain/inventory_report.dart';

/// Botanical green overview card summarizing stock activity and items needing
/// attention soon.
class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({
    super.key,
    required this.report,
    required this.summary,
  });

  final InventoryReport report;
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? scheme.primaryContainer : scheme.primary;
    final foreground = isDark ? scheme.onPrimaryContainer : scheme.onPrimary;
    final trackColor = foreground.withValues(alpha: 0.22);
    final fillColor = isDark ? scheme.primary : scheme.primaryContainer;
    final total = report.batches.length;
    final active = report.activeBatches;
    final ratio = total == 0 ? 0.0 : active / total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.eco_outlined, color: foreground.withValues(alpha: 0.9)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kitchen overview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'No batches tracked yet'
                : '$active of $total ${total == 1 ? 'batch' : 'batches'} in stock',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(fillColor),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: summary.attentionCount > 0
                  ? (isDark ? const Color(0xFF4A3712) : const Color(0xFFFFEFCB))
                  : (isDark
                        ? scheme.surface.withValues(alpha: 0.55)
                        : scheme.primaryContainer),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              summary.attentionCount > 0
                  ? '${summary.attentionCount} active ${summary.attentionCount == 1 ? 'batch needs' : 'batches need'} attention soon'
                  : 'No active batches expiring within 3 days',
              style: TextStyle(
                color: summary.attentionCount > 0
                    ? (isDark
                          ? const Color(0xFFFFD98A)
                          : const Color(0xFF674B00))
                    : (isDark ? scheme.onSurface : scheme.onPrimaryContainer),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
