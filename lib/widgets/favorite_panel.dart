import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/util/product_price_format.dart';
import 'package:api_test/widgets/imat_cart_controls.dart';
import 'package:api_test/widgets/imat_slide_panel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
 
/// Right-side overlay panel showing the user's favorite products.
/// Mirrors the React favorites modal (max-w-2xl, slide from right).
class FavoritesPanel extends StatelessWidget {
  const FavoritesPanel({super.key, required this.onClose});
 
  final VoidCallback onClose;
 
  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final favorites = iMat.favorites;
 
    return ImatSlidePanel(
      title: 'Mina favoriter',
      icon: Icons.favorite,
      maxWidth: ImatSlidePanel.kPanelMaxWidth,
      onClose: onClose,
      child: favorites.isEmpty
          ? const _EmptyState()
          : Builder(
              builder: (context) {
                final controller = ScrollController();
                return Scrollbar(
                  controller: controller,
                  thumbVisibility: true,
                  child: ListView.separated(
                    controller: controller,
                    padding: const EdgeInsets.all(24),
                    itemCount: favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final product = favorites[index];

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: 80,
                                    height: 80,
                                    child: ColoredBox(
                                      color: AppTheme.bg,
                                      child: iMat.getImage(product),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatProductPrice(product),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ImatCartControls(
                                    iMat: iMat,
                                    product: product,
                                    compact: true,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ImatFavoriteButton(
                                  isFavorite: true,
                                  compact: true,
                                  onTap: () => iMat.toggleFavorite(product),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 64, color: AppTheme.border),
          SizedBox(height: 16),
          Text(
            'Inga favoriter ännu',
            style: TextStyle(fontSize: 24, color: AppTheme.textMuted),
          ),
          SizedBox(height: 8),
          Text(
            'Tryck på hjärtat på en vara för att spara den här',
            style: TextStyle(fontSize: 20, color: AppTheme.textFaint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}