
import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:api_test/model/imat/product.dart';
 
/// Right-side overlay panel showing the user's favorite products.
/// Mirrors the React favorites modal (max-w-2xl, slide from right).
class FavoritesPanel extends StatelessWidget {
  const FavoritesPanel({super.key, required this.onClose});
 
  final VoidCallback onClose;
 
  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final favorites = iMat.favorites;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                children: [for (var i = 0; i < favorites.length; i++)
                  ...[
                    SizedBox(height: 8), // padding
                    _buildFavoriteCard(iMat, favorites[i]),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 20,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.border, width: 2),
        ),
      ),
      child: Row(
        children: [
        const Icon(Icons.favorite,
          color: AppTheme.rose,
          size: 28,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text('Mina favoriter',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        GestureDetector(
          onTap: onClose,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.border.withOpacity(0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.close,
              size: 24,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
  }
  
  Widget _buildFavoriteCard(ImatDataHandler iMat, Product favorite) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.border,
          width: 1.5,
        ),
      ),
      child: Row(children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
          child: SizedBox(width: 80, height: 80, child: iMat.getImage(favorite)),
        ),
        SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(favorite.name, 
            style: const TextStyle(fontSize: 16, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 4),
          Text("${favorite.price.toStringAsFixed(2)} ${favorite.unit}"),
          Padding(
            padding: EdgeInsets.all(12),
            child: Row(children: [
              GestureDetector(
                onTap: () => {
                  iMat.shoppingCartAdd(ShoppingItem(favorite))
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: Row(children: [
                      Icon(Icons.add),
                      Text("Lägg till",
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ]),
                  ),
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => {
                  iMat.toggleFavorite(favorite),
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.roseLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.rose,
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: Row(children: [
                      Icon(Icons.favorite, size: 18, color: AppTheme.rose),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ])),
      ]),
    );
  }

/*
(context, index) {
          final product = favorites[index];
          final cartItem = _findCartItem(iMat, product.productId);
          final inCart = cartItem != null && cartItem.amount > 0;
          return Container(
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.border,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // Product image
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14),
                  ),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: iMat.getImage(product),
                  ),
                ),
                const SizedBox(width: 16),
                // Name and price
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name,
                        style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                                          Text(
                                            '${product.price.toStringAsFixed(2)} kr / ${product.unit}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
 
                                    // Buttons
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          // Add to cart
                                          GestureDetector(
                                            onTap: () =>
                                                iMat.shoppingCartAdd(
                                              ShoppingItem(product),
                                            ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.green,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.add,
                                                    size: 16,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    inCart
                                                        ? 'I korg (${cartItem!.amount.toInt()})'
                                                        : 'Lägg till',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
 
                                          // Remove from favorites
                                          GestureDetector(
                                            onTap: () =>
                                                iMat.toggleFavorite(product),
                                            child: Container(
                                              width: 36,
                                              height: 36,
                                              decoration: BoxDecoration(
                                                color: AppTheme.roseLight,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: AppTheme.rose,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: const Icon(
                                                Icons.favorite,
                                                size: 18,
                                                color: AppTheme.rose,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
*/

  
  ShoppingItem? _findCartItem(ImatDataHandler iMat, int productId) {
    try {
      return iMat
          .getShoppingCart()
          .items
          .firstWhere((i) => i.product.productId == productId);
    } catch (_) {
      return null;
    }
  }
}
 
class _EmptyState extends StatelessWidget {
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
            style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
          ),
          SizedBox(height: 8),
          Text(
            'Tryck på hjärtat på en vara för att spara den här',
            style: TextStyle(fontSize: 15, color: AppTheme.textFaint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

 /*
    return GestureDetector(
      // Close when tapping the scrim
      onTap: onClose,
      child: Container(
        color: Colors.black.withOpacity(0.2),
        child: Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            // Don't close when tapping inside the panel
            onTap: () {},
            child: Container(
              width: 520,
              color: AppTheme.bg,
              child: Column(
                children: [
                  // ── Header ────────────────────────────────────────────────
 
                  // ── Content ───────────────────────────────────────────────
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
    */
