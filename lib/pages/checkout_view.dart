import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/credit_card.dart';
import 'package:api_test/model/imat/customer.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/widgets/imat_slide_panel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

typedef CheckoutAuthCallback = void Function({required bool register});

enum _CheckoutStep { cart, delivery, payment, confirm }

extension _StepLabel on _CheckoutStep {
  String get label {
    switch (this) {
      case _CheckoutStep.cart:     return 'Varukorg';
      case _CheckoutStep.delivery: return 'Leverans';
      case _CheckoutStep.payment:  return 'Betalning';
      case _CheckoutStep.confirm:  return 'Bekräfta';
    }
  }

  int get number {
    switch (this) {
      case _CheckoutStep.cart:     return 1;
      case _CheckoutStep.delivery: return 2;
      case _CheckoutStep.payment:  return 3;
      case _CheckoutStep.confirm:  return 4;
    }
  }
}

class CheckoutView extends StatefulWidget {
  const CheckoutView({
    super.key,
    required this.onClose,
    this.onRequireAuth,
  });

  final VoidCallback onClose;
  final CheckoutAuthCallback? onRequireAuth;

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  _CheckoutStep _step = _CheckoutStep.cart;
  String _selectedDelivery = 'tomorrow';
  bool _orderComplete = false;

  static const double _deliveryFee = 49.0;
  final ScrollController _scrollController = ScrollController();

  /// Inline undo for cart step only (same slot as "Töm varukorg").
  List<ShoppingItem>? _cartStepUndoSnapshot;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final cartItems = iMat.getShoppingCart().items;
    final subtotal = iMat.shoppingCartTotal();
    final total = subtotal + _deliveryFee;
    final customer = iMat.getCustomer();
    final card = iMat.getCreditCard();

    if (_orderComplete) {
      return ImatSlidePanel(
        title: 'Kassa',
        icon: Icons.shopping_cart_outlined,
        maxWidth: ImatSlidePanel.kPanelMaxWidth,
        onClose: widget.onClose,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 144,
                height: 144,
                decoration: const BoxDecoration(
                  color: AppTheme.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 88, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Tack för din beställning!',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 36,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.green,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Din order är bekräftad',
                style: TextStyle(fontSize: 24, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Du kommer få ett SMS när varorna är på väg',
                style: TextStyle(fontSize: 20, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ImatSlidePanel(
      title: 'Kassa',
      icon: Icons.shopping_cart_outlined,
      maxWidth: ImatSlidePanel.kPanelMaxWidth,
      onClose: widget.onClose,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: const BoxDecoration(
              color: AppTheme.card,
              border: Border(
                bottom: BorderSide(color: AppTheme.border, width: 2),
              ),
            ),
            child: Row(
              children: [
                for (final step in _CheckoutStep.values) ...[
                  _CheckoutStepChip(
                    step: step,
                    current: _step,
                    onTap: () => _goToStep(step, iMat, customer, card),
                  ),
                  if (step != _CheckoutStep.confirm)
                    Expanded(
                      child: Container(
                        height: 4,
                        color: AppTheme.border,
                      ),
                    ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(24),
                child: _buildStepContent(
                  iMat,
                  cartItems,
                  subtotal,
                  total,
                  customer,
                  card,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onClearCartFromCartView(ImatDataHandler iMat) {
    final snapshot = iMat
        .getShoppingCart()
        .items
        .map((i) => ShoppingItem(i.product, amount: i.amount))
        .toList(growable: false);
    if (snapshot.isEmpty) return;

    setState(() => _cartStepUndoSnapshot = snapshot);
    iMat.shoppingCartClear();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Varukorgen tömdes.'),
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _onUndoCartFromCartView(ImatDataHandler iMat) {
    final snap = _cartStepUndoSnapshot;
    if (snap == null) return;
    iMat.shoppingCartRestore(snap);
    setState(() => _cartStepUndoSnapshot = null);
  }

  static bool isLoggedIn(ImatDataHandler iMat) {
    final customer = iMat.getCustomer();
    final user = iMat.getUser();
    return customer.firstName.isNotEmpty || user.userName.isNotEmpty;
  }

  static String? deliveryValidationError(Customer customer) {
    if (customer.address.trim().isEmpty) {
      return 'Leveransadress saknas. Lägg till adress under leverans eller i din profil.';
    }
    if (customer.postCode.trim().isEmpty) {
      return 'Postnummer saknas.';
    }
    if (customer.postAddress.trim().isEmpty) {
      return 'Ort saknas.';
    }
    return null;
  }

  static String? paymentValidationError(CreditCard card) {
    if (card.cardNumber.trim().isEmpty) {
      return 'Ingen betalmetod sparad. Lägg till betalmetod under betalning eller i din profil.';
    }
    return null;
  }

  void _showValidationMessage(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _promptAuth() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logga in för att fortsätta'),
        content: const Text(
          'Du måste logga in eller skapa ett konto innan du kan gå vidare till leverans och betalning.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Avbryt'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onRequireAuth?.call(register: true);
            },
            child: const Text('Skapa konto'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.header),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onRequireAuth?.call(register: false);
            },
            child: const Text('Logga in'),
          ),
        ],
      ),
    );
  }

  bool _canAccessStep(
    _CheckoutStep step,
    ImatDataHandler iMat,
    Customer customer,
    CreditCard card, {
    bool showMessages = true,
  }) {
    if (step == _CheckoutStep.cart) return true;

    if (!isLoggedIn(iMat)) {
      if (showMessages) _promptAuth();
      return false;
    }

    if (step.index >= _CheckoutStep.payment.index) {
      final addrErr = deliveryValidationError(customer);
      if (addrErr != null) {
        if (showMessages) _showValidationMessage(addrErr);
        return false;
      }
    }

    if (step == _CheckoutStep.confirm) {
      final payErr = paymentValidationError(card);
      if (payErr != null) {
        if (showMessages) _showValidationMessage(payErr);
        return false;
      }
    }

    return true;
  }

  void _goToStep(
    _CheckoutStep step,
    ImatDataHandler iMat,
    Customer customer,
    CreditCard card,
  ) {
    if (!_canAccessStep(step, iMat, customer, card)) return;
    setState(() {
      if (step == _CheckoutStep.cart) _cartStepUndoSnapshot = null;
      _step = step;
    });
  }

  void _tryAdvanceFromCart(ImatDataHandler iMat) {
    if (!isLoggedIn(iMat)) {
      _promptAuth();
      return;
    }
    setState(() {
      _cartStepUndoSnapshot = null;
      _step = _CheckoutStep.delivery;
    });
  }

  void _tryAdvanceFromDelivery(Customer customer) {
    final err = deliveryValidationError(customer);
    if (err != null) {
      _showValidationMessage(err);
      return;
    }
    setState(() => _step = _CheckoutStep.payment);
  }

  void _tryAdvanceFromPayment(CreditCard card) {
    final err = paymentValidationError(card);
    if (err != null) {
      _showValidationMessage(err);
      return;
    }
    setState(() => _step = _CheckoutStep.confirm);
  }

  Widget _buildStepContent(
    ImatDataHandler iMat,
    items,
    double subtotal,
    double total,
    customer,
    card,
  ) {
    switch (_step) {
      case _CheckoutStep.cart:
        return _CartStep(
          iMat: iMat,
          items: items,
          subtotal: subtotal,
          deliveryFee: _deliveryFee,
          total: total,
          showInlineUndo: _cartStepUndoSnapshot != null,
          onClearCart: () => _onClearCartFromCartView(iMat),
          onUndoCart: () => _onUndoCartFromCartView(iMat),
          onNext: () => _tryAdvanceFromCart(iMat),
        );

      case _CheckoutStep.delivery:
        return _DeliveryStep(
          customer: customer,
          onChangeAddress: _showChangeAddressDialog,
          selected: _selectedDelivery,
          onSelect: (v) => setState(() => _selectedDelivery = v),
          onBack: () => setState(() => _step = _CheckoutStep.cart),
          onNext: () => _tryAdvanceFromDelivery(customer),
        );

      case _CheckoutStep.payment:
        return _PaymentStep(
          card: card,
          onChangePaymentMethod: _showChangePaymentMethodDialog,
          onBack: () => setState(() => _step = _CheckoutStep.delivery),
          onNext: () => _tryAdvanceFromPayment(card),
        );

      case _CheckoutStep.confirm:
        return _ConfirmStep(
          iMat: iMat,
          items: items,
          subtotal: subtotal,
          deliveryFee: _deliveryFee,
          total: total,
          customer: customer,
          card: card,
          selectedDelivery: _selectedDelivery,
          onBack: () => setState(() => _step = _CheckoutStep.payment),
          onConfirm: () async {
            if (!_canAccessStep(
              _CheckoutStep.confirm,
              iMat,
              customer,
              card,
            )) {
              return;
            }
            iMat.placeOrder();
            setState(() => _orderComplete = true);
            await Future.delayed(const Duration(seconds: 4));
            if (mounted) widget.onClose();
          },
        );
    }
  }

  Future<void> _showChangeAddressDialog() async {
    final handler = context.read<ImatDataHandler>();
    final current = handler.getCustomer();
    final addressCtrl = TextEditingController(text: current.address);
    final postCodeCtrl = TextEditingController(text: current.postCode);
    final postAddressCtrl = TextEditingController(text: current.postAddress);

    final res = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ändra adress'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Adress'),
            ),
            TextField(
              controller: postCodeCtrl,
              decoration: const InputDecoration(labelText: 'Postnummer'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: postAddressCtrl,
              decoration: const InputDecoration(labelText: 'Ort'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Avbryt'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.header),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Spara'),
          ),
        ],
      ),
    );

    if (res == true) {
      final updated = Customer(
        current.firstName,
        current.lastName,
        current.phoneNumber,
        current.mobilePhoneNumber,
        current.email,
        addressCtrl.text.trim(),
        postCodeCtrl.text.trim(),
        postAddressCtrl.text.trim(),
      );
      handler.setCustomer(updated);
    }
  }

  Future<void> _showChangePaymentMethodDialog() async {
    final handler = context.read<ImatDataHandler>();
    final current = handler.getCreditCard();
    final typeCtrl = TextEditingController(text: current.cardType);
    final numberCtrl = TextEditingController(text: current.cardNumber);
    final monthCtrl = TextEditingController(text: current.validMonth.toString());
    final yearCtrl = TextEditingController(text: current.validYear.toString());

    final res = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ändra betalmetod'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(labelText: 'Korttyp (t.ex. Visa)'),
            ),
            TextField(
              controller: numberCtrl,
              decoration: const InputDecoration(labelText: 'Kortnummer'),
              keyboardType: TextInputType.number,
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: monthCtrl,
                    decoration: const InputDecoration(labelText: 'Månad'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: yearCtrl,
                    decoration: const InputDecoration(labelText: 'År'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Avbryt'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.header),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Spara'),
          ),
        ],
      ),
    );

    if (res == true) {
      final m = int.tryParse(monthCtrl.text.trim());
      final y = int.tryParse(yearCtrl.text.trim());

      final updated = CreditCard(
        typeCtrl.text.trim(),
        current.holdersName,
        m ?? current.validMonth,
        y ?? current.validYear,
        numberCtrl.text.trim(),
        current.verificationCode,
      );
      handler.setCreditCard(updated);
    }
  }
}

class _CheckoutStepChip extends StatelessWidget {
  const _CheckoutStepChip({
    required this.step,
    required this.current,
    required this.onTap,
  });

  final _CheckoutStep step;
  final _CheckoutStep current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = step == current;
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppTheme.header : AppTheme.border,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${step.number}',
              style: TextStyle(
                fontSize: 20,
                color: active ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            step.label,
            style: TextStyle(
              fontSize: 18,
              color: active ? AppTheme.header : AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 1: Cart review
// ─────────────────────────────────────────────────────────────────────────────
class _CartStep extends StatelessWidget {
  const _CartStep({
    required this.iMat,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.showInlineUndo,
    required this.onClearCart,
    required this.onUndoCart,
    required this.onNext,
  });

  final ImatDataHandler iMat;
  final List items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final bool showInlineUndo;
  final VoidCallback onClearCart;
  final VoidCallback onUndoCart;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Din varukorg',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 168,
              height: 44,
              child: Align(
                alignment: Alignment.centerRight,
                child: showInlineUndo
                    ? FilledButton(
                        onPressed: onUndoCart,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.header,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Ångra',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : items.isNotEmpty
                        ? FilledButton.icon(
                            onPressed: onClearCart,
                            icon: const Icon(Icons.delete_outline, size: 20),
                            label: const Text('Töm varukorg'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.rose,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Item list
        ...items.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: iMat.getImage(item.product),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: const TextStyle(
                          fontSize: 20,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${item.amount.toInt()} × ${item.product.price.toStringAsFixed(2)} kr',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(item.product.price * item.amount).toStringAsFixed(2)} kr',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Totals
        _SummaryCard(
          subtotal: subtotal,
          deliveryFee: deliveryFee,
          total: total,
        ),

        const SizedBox(height: 24),

        _PrimaryButton(
          label: 'Fortsätt till leverans →',
          onTap: onNext,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 2: Delivery
// ─────────────────────────────────────────────────────────────────────────────
class _DeliveryStep extends StatelessWidget {
  const _DeliveryStep({
    required this.customer,
    required this.onChangeAddress,
    required this.selected,
    required this.onSelect,
    required this.onBack,
    required this.onNext,
  });

  final dynamic customer;
  final VoidCallback onChangeAddress;
  final String selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;
  final VoidCallback onNext;

  static const _slots = [
    ('tomorrow', 'Imorgon', 'Kl 10:00 – 14:00'),
    ('friday', 'Fredag', 'Kl 14:00 – 18:00'),
    ('saturday', 'Lördag', 'Kl 09:00 – 13:00'),
  ];

  @override
  Widget build(BuildContext context) {
    final hasAddress = customer.address.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Välj leveranstid',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 20),

        // Address card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: AppTheme.header, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Leveransadress',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onChangeAddress,
                          child: const Text('Ändra adress'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (hasAddress) ...[
                      Text(
                        customer.address,
                        style: const TextStyle(
                          fontSize: 17,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      Text(
                        '${customer.postCode} ${customer.postAddress}',
                        style: const TextStyle(
                          fontSize: 17,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ] else
                      const Text(
                        'Ingen adress sparad. Fyll i din adress under Mitt konto.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textMuted,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Time slots
        ..._slots.map(
          (slot) {
            final (id, title, time) = slot;
            final isSelected = selected == id;
            return GestureDetector(
              onTap: () => onSelect(id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.header : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF16406A)
                        : Colors.grey.shade300,
                    width: isSelected ? 3 : 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 36,
                      color: isSelected
                          ? Colors.white
                          : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 17,
                            color: isSelected
                                ? Colors.white.withOpacity(0.85)
                                : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(child: _SecondaryButton(label: '← Tillbaka', onTap: onBack)),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _PrimaryButton(label: 'Fortsätt till betalning →', onTap: onNext),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 3: Payment
// ─────────────────────────────────────────────────────────────────────────────
class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.card,
    required this.onChangePaymentMethod,
    required this.onBack,
    required this.onNext,
  });

  final dynamic card;
  final VoidCallback onChangePaymentMethod;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final hasCard = card.cardNumber.isNotEmpty;
    final lastFour = hasCard && card.cardNumber.length >= 4
        ? card.cardNumber.substring(card.cardNumber.length - 4)
        : '????';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Välj betalningssätt',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.header, width: 2.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.credit_card,
                    color: AppTheme.header,
                    size: 36,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Sparad betalmetod',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: onChangePaymentMethod,
                              child: const Text('Ändra betalmetod'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (hasCard) ...[
                          Text(
                            '💳 ${card.cardType.isNotEmpty ? card.cardType : "Kort"} ••••$lastFour',
                            style: const TextStyle(
                              fontSize: 17,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          Text(
                            'Utgår ${card.validMonth.toString().padLeft(2, '0')}/${card.validYear}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textFaint,
                            ),
                          ),
                        ] else
                          const Text(
                            'Inget kort sparat. Lägg till via Mitt konto.',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.textMuted,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppTheme.header,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock, color: AppTheme.header, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Betalning sker säkert vid leverans med kortterminalen',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppTheme.header,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const Center(
            child: Text(
              'Du betalar när varorna levereras hem till dig',
              style: TextStyle(fontSize: 16, color: AppTheme.textMuted),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(child: _SecondaryButton(label: '← Tillbaka', onTap: onBack)),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _PrimaryButton(
                label: 'Fortsätt till bekräftelse →',
                onTap: onNext,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 4: Confirm
// ─────────────────────────────────────────────────────────────────────────────
class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({
    required this.iMat,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.customer,
    required this.card,
    required this.selectedDelivery,
    required this.onBack,
    required this.onConfirm,
  });

  final ImatDataHandler iMat;
  final List items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final dynamic customer;
  final dynamic card;
  final String selectedDelivery;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  String get _deliveryLabel {
    switch (selectedDelivery) {
      case 'tomorrow': return 'Imorgon kl 10:00 – 14:00';
      case 'friday':   return 'Fredag kl 14:00 – 18:00';
      case 'saturday': return 'Lördag kl 09:00 – 13:00';
      default:         return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasCard = card.cardNumber.isNotEmpty;
    final lastFour = hasCard && card.cardNumber.length >= 4
        ? card.cardNumber.substring(card.cardNumber.length - 4)
        : '????';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bekräfta din beställning',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 20),

        // Address + delivery
        _ConfirmCard(
          icon: Icons.location_on,
          title: 'Leveransadress',
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (customer.address.isNotEmpty)
                Text(
                  '${customer.address}, ${customer.postCode} ${customer.postAddress}',
                  style: const TextStyle(fontSize: 17, color: AppTheme.textMuted),
                )
              else
                const Text(
                  'Storgatan 12, 412 63 Göteborg',
                  style: TextStyle(fontSize: 17, color: AppTheme.textMuted),
                ),
              Text(
                _deliveryLabel,
                style: const TextStyle(fontSize: 17, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Payment method
        _ConfirmCard(
          icon: Icons.credit_card,
          title: 'Betalning',
          content: Text(
            hasCard
                ? '${card.cardType.isNotEmpty ? card.cardType : "Kort"} ••••$lastFour vid leverans (utgår ${card.validMonth.toString().padLeft(2, '0')}/${card.validYear})'
                : 'Visa ••••4532 vid leverans',
            style: const TextStyle(fontSize: 17, color: AppTheme.textMuted),
          ),
        ),
        const SizedBox(height: 12),

        // Items + totals
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dina varor (${items.length} produkter)',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.amount.toInt()} × ${item.product.name}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        '${(item.product.price * item.amount).toStringAsFixed(2)} kr',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 24, thickness: 2, color: Color(0xFFE5E7EB)),
              _SummaryCard(
                subtotal: subtotal,
                deliveryFee: deliveryFee,
                total: total,
                compact: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // SMS notice
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
          ),
          child: const Row(
            children: [
              Text('✓ ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  'Du får SMS när varorna är på väg till dig',
                  style: TextStyle(fontSize: 16, color: AppTheme.textPrimary),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(child: _SecondaryButton(label: '← Tillbaka', onTap: onBack)),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _PrimaryButton(
                label: 'Bekräfta och beställ ✓',
                onTap: onConfirm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable widgets
// ─────────────────────────────────────────────────────────────────────────────
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    this.compact = false,
  });

  final double subtotal;
  final double deliveryFee;
  final double total;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return compact
        ? Column(
            children: [
              _row('Summa varor:', '${subtotal.toStringAsFixed(2)} kr', 16),
              const SizedBox(height: 6),
              _row('Leveransavgift:', '${deliveryFee.toStringAsFixed(2)} kr', 16),
              const SizedBox(height: 8),
              _row('Totalt:', '${total.toStringAsFixed(2)} kr', 22, bold: true),
            ],
          )
        : Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: Column(
              children: [
                _row('Summa varor:', '${subtotal.toStringAsFixed(2)} kr', 18),
                const SizedBox(height: 10),
                _row('Leveransavgift:', '${deliveryFee.toStringAsFixed(2)} kr', 18),
                const Divider(height: 24, thickness: 3, color: Color(0xFFD1D5DB)),
                _row('Totalt:', '${total.toStringAsFixed(2)} kr', 26, bold: true),
              ],
            ),
          );
  }

  Widget _row(String label, String value, double size, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: size,
            color: AppTheme.textPrimary,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: size,
            color: AppTheme.textPrimary,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class _ConfirmCard extends StatelessWidget {
  const _ConfirmCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  final IconData icon;
  final String title;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.header, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                content,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppTheme.green,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade800,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}