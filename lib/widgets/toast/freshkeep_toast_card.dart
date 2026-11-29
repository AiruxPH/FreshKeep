import 'package:flutter/material.dart';

/// Compact floating notification card with optional action and tap-to-dismiss.
class FreshKeepToastCard extends StatelessWidget {
  const FreshKeepToastCard({
    super.key,
    required this.message,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final VoidCallback onDismiss;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.inverseSurface,
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDismiss,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            actionLabel != null ? 6 : 12,
            actionLabel != null ? 8 : 16,
            actionLabel != null ? 6 : 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: scheme.onInverseSurface),
                ),
              ),
              if (actionLabel != null)
                TextButton(
                  onPressed: () {
                    onDismiss();
                    onAction?.call();
                  },
                  child: Text(
                    actionLabel!,
                    style: TextStyle(
                      color: scheme.inversePrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
