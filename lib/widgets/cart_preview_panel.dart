import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/util/product_price_format.dart';
import 'package:api_test/widgets/imat_cart_controls.dart';
import 'package:flutter/material.dart';

/// Cart dropdown shown above all content (high z-index).
class CartPreviewPanel extends StatefulWidget {
  const CartPreviewPanel({
    super.key,
    required this.cartItems,
    required this.iMat,
    required this.onHoverEnter,
    required this.onHoverExit,
  });

  final List<ShoppingItem> cartItems;
  final ImatDataHandler iMat;
  final VoidCallback onHoverEnter;
  final VoidCallback onHoverExit;

  @override
  State<CartPreviewPanel> createState() => _CartPreviewPanelState();
}

class _CartPreviewPanelState extends State<CartPreviewPanel> {
  /// Snapshot for inline undo after clearing from this popup only.
  List<ShoppingItem>? _undoSnapshot;

  void _clearCart() {
    if (widget.cartItems.isEmpty) return;
    final snapshot = widget.cartItems
        .map((i) => ShoppingItem(i.product, amount: i.amount))
        .toList(growable: false);
    setState(() => _undoSnapshot = snapshot);
    widget.iMat.shoppingCartClear();
  }

  void _undoClear() {
    final snap = _undoSnapshot;
    if (snap == null) return;
    widget.iMat.shoppingCartRestore(snap);
    setState(() => _undoSnapshot = null);
  }

  @override
  void didUpdateWidget(CartPreviewPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If cart was repopulated from elsewhere while we had a pending undo, drop stale snapshot.
    if (_undoSnapshot != null && widget.cartItems.isNotEmpty) {
      setState(() => _undoSnapshot = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = widget.cartItems;
    final total = cartItems.fold<double>(
      0,
      (s, i) => s + i.product.price * i.amount,
    );

    final showClear = _undoSnapshot == null && cartItems.isNotEmpty;
    final showUndo = _undoSnapshot != null;

    return MouseRegion(
      onEnter: (_) => widget.onHoverEnter(),
      onExit: (_) => widget.onHoverExit(),
      child: Material(
        elevation: 24,
        shadowColor: Colors.black45,
        borderRadius: BorderRadius.circular(16),
        color: AppTheme.card,
        child: Container(
          width: 500,
          constraints: const BoxConstraints(maxHeight: 480),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      child: Text(
                        'Din varukorg',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    // Fixed width keeps layout stable when switching Töm ↔ Ångra
                    SizedBox(
                      width: 118,
                      height: 36,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: showUndo
                            ? TextButton(
                                onPressed: _undoClear,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.header,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Ångra',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : showClear
                                ? TextButton(
                                    onPressed: _clearCart,
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.rose,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Töm varukorg',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppTheme.border),
              Flexible(
                child: Builder(
                  builder: (context) {
                    final controller = ScrollController();
                    return Scrollbar(
                      controller: controller,
                      thumbVisibility: true,
                      child: ListView.separated(
                        controller: controller,
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: cartItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final item = cartItems[i];
                          return Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: ColoredBox(
                                    color: AppTheme.bg,
                                    child: widget.iMat.getImage(item.product),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      formatProductPrice(item.product),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ImatCartControls(
                                iMat: widget.iMat,
                                product: item.product,
                                preview: true,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(item.product.price * item.amount).toStringAsFixed(2)} kr',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1, color: AppTheme.border),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Totalt:',
                      style: TextStyle(
                        fontSize: 24,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${total.toStringAsFixed(2)} kr',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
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
}
