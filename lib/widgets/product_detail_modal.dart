import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/product.dart';
import 'package:api_test/model/imat/product_detail.dart';
import 'package:api_test/util/product_price_format.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'package:flutter/services.dart';

/// Product detail modal matching React `ProductScreen` product popup.
class ProductDetailModal extends StatelessWidget {
  const ProductDetailModal({
    super.key,
    required this.product,
    required this.onClose,
  });

  final Product product;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final isFav = iMat.isFavorite(product);
    final cartItem = _findCartItem(iMat);
    final inCart = cartItem != null && cartItem.amount > 0;
    final count = cartItem?.amount.toInt() ?? 0;

    final viewHeight = MediaQuery.sizeOf(context).height;
    final maxModalHeight = math.max(420.0, viewHeight - 48.0);
    final imageHeight = (maxModalHeight * 0.42).clamp(180.0, 320.0);

    final scrollController = ScrollController();
    final detail = iMat.getDetail(product);
    final descriptionText = _descriptionFromDetail(detail);

    return Material(
      color: const Color(0x261B4F7C),
      child: GestureDetector(
        onTap: onClose,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 672, maxHeight: maxModalHeight),
              child: Container(
                margin: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Stack(
                      children: [
                        SizedBox(
                          height: imageHeight,
                          width: double.infinity,
                          child: ColoredBox(
                            color: AppTheme.bg,
                            child: iMat.getImage(product),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: IconButton(
                            onPressed: onClose,
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.card,
                            ),
                            icon: const Icon(Icons.close, size: 28),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Scrollbar(
                        controller: scrollController,
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                formatProductPrice(product),
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.bg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Om produkten',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      descriptionText,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        height: 1.5,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: inCart
                                        ? _QtyRowEditable(
                                            iMat: iMat,
                                            cartItem: cartItem,
                                            count: count,
                                            large: true,
                                          )
                                        : _AddButton(
                                            label: 'Lägg till i varukorg',
                                            onTap: () => iMat.shoppingCartAdd(
                                              ShoppingItem(product),
                                            ),
                                            large: true,
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  _FavoriteButton(
                                    isFav: isFav,
                                    large: true,
                                    onTap: () => iMat.toggleFavorite(product),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _descriptionFromDetail(ProductDetail? detail) {
    final text = detail?.description.trim() ?? '';
    if (text.isEmpty) return 'Ingen beskrivning tillgänglig.';
    return text;
  }

  ShoppingItem? _findCartItem(ImatDataHandler iMat) {
    try {
      return iMat.getShoppingCart().items.firstWhere(
        (i) => i.product.productId == product.productId,
      );
    } catch (_) {
      return null;
    }
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.label,
    required this.onTap,
    this.large = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.green,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: large ? 16 : 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Colors.white, size: large ? 22 : 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: large ? 20 : 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QtyRowEditable extends StatefulWidget {
  const _QtyRowEditable({
    required this.iMat,
    required this.cartItem,
    required this.count,
    this.large = false,
  });

  final ImatDataHandler iMat;
  final ShoppingItem cartItem;
  final int count;
  final bool large;

  @override
  State<_QtyRowEditable> createState() => _QtyRowEditableState();
}

class _QtyRowEditableState extends State<_QtyRowEditable> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit(String raw) {
    final parsed = int.tryParse(raw);
    final safe = (parsed == null || parsed < 1) ? 1 : parsed;
    final delta = safe - widget.count;
    if (delta != 0) {
      widget.iMat.shoppingCartUpdate(widget.cartItem, delta: delta.toDouble());
    }
    if (!_focus.hasFocus) _controller.text = '$safe';
  }

  @override
  Widget build(BuildContext context) {
    final btn = widget.large ? 64.0 : 48.0;
    final icon = widget.large ? 28.0 : 20.0;
    final fontSize = widget.large ? 24.0 : 18.0;

    if (!_focus.hasFocus) {
      final desired = '${widget.count}';
      if (_controller.text != desired) _controller.text = desired;
    }

    return Row(
      children: [
        _CircleBtn(
          size: btn,
          color: AppTheme.rose,
          icon: Icons.remove,
          iconSize: icon,
          onTap: () => widget.iMat.shoppingCartUpdate(widget.cartItem, delta: -1),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppTheme.green, width: widget.large ? 3 : 2),
            ),
            alignment: Alignment.center,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) {
                if (v.isEmpty) return;
                _commit(v);
              },
              onSubmitted: _commit,
              onEditingComplete: () => _commit(_controller.text),
            ),
          ),
        ),
        _CircleBtn(
          size: btn,
          color: AppTheme.green,
          icon: Icons.add,
          iconSize: icon,
          onTap: () => widget.iMat.shoppingCartAdd(
            ShoppingItem(widget.cartItem.product),
          ),
        ),
      ],
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.size,
    required this.color,
    required this.icon,
    required this.iconSize,
    required this.onTap,
  });

  final double size;
  final Color color;
  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: iconSize),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFav,
    required this.onTap,
    this.large = false,
  });

  final bool isFav;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 64.0 : 56.0;
    return Material(
      color: isFav ? AppTheme.rose : AppTheme.roseLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: isFav ? AppTheme.rose : const Color(0xFFF0B8C3),
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.white : AppTheme.rose,
            size: large ? 24 : 20,
          ),
        ),
      ),
    );
  }
}
