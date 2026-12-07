import 'package:flutter/widgets.dart';

/// Dismisses any active text-field focus when the user taps outside an
/// editable input, without intercepting button taps or scroll gestures.
class DismissKeyboardOnTap extends StatelessWidget {
  const DismissKeyboardOnTap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        final focus = FocusManager.instance.primaryFocus;
        if (focus != null && focus.hasFocus) {
          focus.unfocus();
        }
      },
      child: child,
    );
  }
}
