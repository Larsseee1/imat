import 'package:api_test/app_theme.dart';
import 'package:api_test/widgets/imat_slide_panel.dart';
import 'package:flutter/material.dart';

/// Help panel matching React `ProductScreen` help modal.
class HelpView extends StatelessWidget {
  const HelpView({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final controller = ScrollController();
    return ImatSlidePanel(
      title: 'Hjälp & Kundtjänst',
      icon: Icons.help_outline,
      maxWidth: ImatSlidePanel.kPanelMaxWidth,
      onClose: onClose,
      child: Scrollbar(
        controller: controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
            _section(
              title: '📞 Kontakta oss',
              lines: const [
                'Telefon: 020-123 456',
                'E-post: kundservice@imat.se',
                'Öppettider: Mån-Fre 08:00-20:00',
              ],
            ),
            const SizedBox(height: 24),
            _section(
              title: '🛒 Hur handlar jag?',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _HelpStep('Välj kategori i menyn till vänster'),
                  _HelpStep('Klicka på "Lägg till" för att lägga varor i kundvagnen'),
                  _HelpStep('Klicka på "Kassa" när du är klar'),
                  _HelpStep('Välj leveranstid och bekräfta din order'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _section(
              title: '🚚 Leverans',
              lines: const [
                'Vi levererar direkt hem till dig!',
                'Leveransavgift: 49 kr',
                'Du betalar med kort när varorna levereras',
              ],
            ),
            const SizedBox(height: 24),
            _section(
              title: '💳 Betalning',
              lines: const [
                'Vi accepterar alla vanliga betalkort',
                'Betalning sker säkert vid leverans',
              ],
            ),
            const SizedBox(height: 24),
            _section(
              title: '❓ Vanliga frågor',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Kan jag ändra min order?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Ring oss så snart som möjligt på 020-123 456',
                    style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Vad gör jag om en vara saknas?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kontakta kundservice så hjälper vi dig',
                    style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    List<String>? lines,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (lines != null)
            ...lines.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l,
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ),
          if (child != null) child,
        ],
      ),
    );
  }
}

class _HelpStep extends StatelessWidget {
  const _HelpStep(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 20, color: AppTheme.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
