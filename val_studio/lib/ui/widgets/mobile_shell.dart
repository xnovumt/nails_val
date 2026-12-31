import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Wraps the app so mobile devices render edge-to-edge natively,
/// while wide web/desktop viewports showcase a centered Mobile-First canvas.
class MobileFirstShell extends StatelessWidget {
  const MobileFirstShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 520) {
          return child;
        }
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF4ECE8), Color(0xFFFAF7F5), Color(0xFFEFE5DF)],
            ),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Container(
            width: 430,
            constraints: BoxConstraints(maxHeight: constraints.maxHeight - 32),
            decoration: BoxDecoration(
              color: ValColors.background,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: ValColors.border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: ValColors.espresso.withValues(alpha: 0.10),
                  blurRadius: 36,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}
