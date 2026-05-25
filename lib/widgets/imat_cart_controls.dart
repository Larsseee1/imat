import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/product.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/widgets/imat_hover.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Cart +/- controls matching React product card / favorites / preview.
class ImatCartControls extends StatefulWidget {
  const ImatCartControls({
    super.key,
    required this.iMat,
    required this.product,
    this.compact = false,
    this.preview = false,
  });

  final ImatDataHandler iMat;
  final Product product;
  final bool compact;
  final bool preview;

  @override
  State<ImatCartControls> createState() => _ImatCartControlsState();
}

class _ImatCartControlsState extends State<ImatCartControls> {
  final TextEditingController _qtyController = TextEditingController();
  final FocusNode _qtyFocus = FocusNode();

  final TextEditingController _addQtyController = TextEditingController(text: '1');
  int _addQty = 1;

  @override
  void dispose() {
    _qtyController.dispose();
    _qtyFocus.dispose();
    _addQtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartItem = _findCartItem();
    final inCart = cartItem != null && cartItem.amount > 0;
    final count = cartItem?.amount.toInt() ?? 0;

    if (inCart && !widget.preview && !_qtyFocus.hasFocus) {
      final desired = '$count';
      if (_qtyController.text != desired) _qtyController.text = desired;
    }

    if (inCart) {
      final btnSize = widget.preview ? 32.0 : (widget.compact ? 40.0 : 48.0);
      final iconSize = widget.preview ? 14.0 : (widget.compact ? 18.0 : 20.0);
      final fontSize = widget.preview ? 16.0 : (widget.compact ? 18.0 : 18.0);

      return Row(
        mainAxisSize: widget.preview ? MainAxisSize.min : MainAxisSize.max,
        children: [
          _CircleBtn(
            size: btnSize,
            color: AppTheme.rose,
            icon: Icons.remove,
            iconSize: iconSize,
            onTap: () => widget.iMat.shoppingCartUpdate(cartItem, delta: -1),
          ),
          if (widget.preview)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            )
          else
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppTheme.green, width: 2),
                ),
                alignment: Alignment.center,
                child: TextField(
                  controller: _qtyController,
                  focusNode: _qtyFocus,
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
                    if (v.isEmpty) return; // allow empty while typing
                    final next = int.tryParse(v);
                    if (next == null) return;
                    final safe = next < 1 ? 1 : next;
                    final delta = safe - count;
                    if (delta != 0) {
                      widget.iMat.shoppingCartUpdate(
                        cartItem,
                        delta: delta.toDouble(),
                      );
                    }
                  },
                  onSubmitted: (v) {
                    final next = int.tryParse(v);
                    final safe = (next == null || next < 1) ? 1 : next;
                    final delta = safe - count;
                    if (delta != 0) {
                      widget.iMat.shoppingCartUpdate(
                        cartItem,
                        delta: delta.toDouble(),
                      );
                    }
                    if (!_qtyFocus.hasFocus) _qtyController.text = '$safe';
                  },
                ),
              ),
            ),
          _CircleBtn(
            size: btnSize,
            color: AppTheme.green,
            icon: Icons.add,
            iconSize: iconSize,
            onTap: () => widget.iMat.shoppingCartAdd(ShoppingItem(widget.product)),
          ),
        ],
      );
    }

    if (widget.compact || widget.preview) {
      return ImatHoverSurface(
        color: AppTheme.green,
        hoverColor: darken(AppTheme.green),
        borderRadius: BorderRadius.circular(999),
        onTap: () => widget.iMat.shoppingCartAdd(ShoppingItem(widget.product)),
        padding: EdgeInsets.symmetric(
          horizontal: widget.preview ? 16 : 24,
          vertical: widget.preview ? 8 : 12,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: widget.preview ? 18 : 18),
            if (!widget.preview) ...[
              const SizedBox(width: 8),
              Text(
                'Lägg till',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.compact ? 18 : 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Non-compact add state: allow typing quantity before adding.
    return Row(
      children: [
        SizedBox(
          width: 72,
          height: 48,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppTheme.border, width: 2),
            ),
            alignment: Alignment.center,
            child: TextField(
              controller: _addQtyController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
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
                final parsed = int.tryParse(v);
                if (parsed == null) return;
                final safe = parsed < 1 ? 1 : parsed;
                if (safe != _addQty) setState(() => _addQty = safe);
              },
              onSubmitted: (v) {
                final parsed = int.tryParse(v);
                final safe = (parsed == null || parsed < 1) ? 1 : parsed;
                _addQtyController.text = '$safe';
                if (safe != _addQty) setState(() => _addQty = safe);
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ImatHoverSurface(
            color: AppTheme.green,
            hoverColor: darken(AppTheme.green),
            borderRadius: BorderRadius.circular(999),
            onTap: () => widget.iMat.shoppingCartAdd(
              ShoppingItem(widget.product, amount: _addQty.toDouble()),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text(
                  'Lägg till',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ShoppingItem? _findCartItem() {
    try {
      return widget.iMat.getShoppingCart().items.firstWhere(
        (i) => i.product.productId == widget.product.productId,
      );
    } catch (_) {
      return null;
    }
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
    return ImatHoverSurface(
      color: color,
      hoverColor: darken(color),
      borderRadius: BorderRadius.circular(size / 2),
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}

class ImatFavoriteButton extends StatelessWidget {
  const ImatFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.compact = false,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final w = compact ? 48.0 : 56.0;
    final base = isFavorite ? AppTheme.rose : AppTheme.roseLight;
    return ImatHoverSurface(
      color: base,
      hoverColor: isFavorite ? darken(AppTheme.rose) : const Color(0xFFF5D0D8),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color: isFavorite ? AppTheme.rose : const Color(0xFFF0B8C3),
        width: 2,
      ),
      onTap: onTap,
      child: SizedBox(
        width: w,
        height: w,
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.white : AppTheme.rose,
          size: 20,
        ),
      ),
    );
  }
}
