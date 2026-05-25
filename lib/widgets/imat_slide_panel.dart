import 'package:api_test/app_theme.dart';
import 'package:flutter/material.dart';

/// Right-aligned slide-over panel matching React overlay screens.
class ImatSlidePanel extends StatelessWidget {
  /// Reference width used by Favoriter, Hjälp, Kassa, and related overlays.
  static const double kPanelMaxWidth = 672;

  const ImatSlidePanel({
    super.key,
    required this.title,
    required this.icon,
    required this.onClose,
    required this.child,
    this.maxWidth = kPanelMaxWidth,
    this.headerActions,
  });

  final String title;
  final IconData icon;
  final VoidCallback onClose;
  final Widget child;
  final double maxWidth;
  final List<Widget>? headerActions;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final panelWidth = width > maxWidth ? maxWidth : width;

    return Material(
      color: const Color(0x261B4F7C),
      child: GestureDetector(
        onTap: onClose,
        behavior: HitTestBehavior.opaque,
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {},
            child: SizedBox(
              width: panelWidth,
              height: double.infinity,
              child: ColoredBox(
                color: AppTheme.bg,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      decoration: const BoxDecoration(
                        color: AppTheme.card,
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.border,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, size: 32, color: AppTheme.header),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 36,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (headerActions != null) ...headerActions!,
                          IconButton(
                            onPressed: onClose,
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.border,
                              foregroundColor: AppTheme.textPrimary,
                            ),
                            icon: const Icon(Icons.close, size: 28),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
