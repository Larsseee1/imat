import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  _CheckoutStep _step = _CheckoutStep.cart;
  String _selectedDelivery = 'tomorrow';
  bool _orderComplete = false;

  static const double _deliveryFee = 49.0;

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final cartItems = iMat.getShoppingCart().items;
    final subtotal = iMat.shoppingCartTotal();
    final total = subtotal + _deliveryFee;
    final customer = iMat.getCustomer();
    final card = iMat.getCreditCard();

    // ── Order success screen ──────────────────────────────────────────────
    if (_orderComplete) {
      return Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  color: AppTheme.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 90,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Tack för din beställning!',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.green,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Din order är bekräftad',
                style: TextStyle(fontSize: 22, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 8),
              const Text(
                'Du kommer få ett SMS när varorna är på väg',
                style: TextStyle(fontSize: 18, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Container(
            color: const Color(0xFF38BDF8),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 22),
                  label: const Text('Tillbaka till butiken'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Kassa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Progress indicator ─────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final step in _CheckoutStep.values) ...[
                  _StepIndicator(
                    step: step,
                    currentStep: _step,
                    onTap: () => setState(() => _step = step),
                  ),
                  if (step != _CheckoutStep.confirm)
                    Container(
                      width: 60,
                      height: 3,
                      color: step.index < _step.index
                          ? AppTheme.header
                          : Colors.grey.shade300,
                    ),
                ],
              ],
            ),
          ),

          // ── Step content ───────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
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
          ),
        ],
      ),
    );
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
          onNext: () => setState(() => _step = _CheckoutStep.delivery),
        );

      case _CheckoutStep.delivery:
        return _DeliveryStep(
          customer: customer,
          selected: _selectedDelivery,
          onSelect: (v) => setState(() => _selectedDelivery = v),
          onBack: () => setState(() => _step = _CheckoutStep.cart),
          onNext: () => setState(() => _step = _CheckoutStep.payment),
        );

      case _CheckoutStep.payment:
        return _PaymentStep(
          card: card,
          onBack: () => setState(() => _step = _CheckoutStep.delivery),
          onNext: () => setState(() => _step = _CheckoutStep.confirm),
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
            iMat.placeOrder();
            setState(() => _orderComplete = true);
            await Future.delayed(const Duration(seconds: 4));
            if (mounted) Navigator.pop(context);
          },
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step indicator widget
// ─────────────────────────────────────────────────────────────────────────────
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.step,
    required this.currentStep,
    required this.onTap,
  });

  final _CheckoutStep step;
  final _CheckoutStep currentStep;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isActive = step == currentStep;
    final isDone = step.index < currentStep.index;

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isActive || isDone
                  ? AppTheme.header
                  : Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 22)
                  : Text(
                      '${step.number}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            step.label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isActive ? AppTheme.header : Colors.grey.shade500,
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
    required this.onNext,
  });

  final ImatDataHandler iMat;
  final List items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Din varukorg',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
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
    required this.selected,
    required this.onSelect,
    required this.onBack,
    required this.onNext,
  });

  final dynamic customer;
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Leveransadress',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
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
    required this.onBack,
    required this.onNext,
  });

  final dynamic card;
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
                        const Text(
                          'Sparad betalmetod',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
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
                ? '${card.cardType.isNotEmpty ? card.cardType : "Kort"} ••••$lastFour vid leverans'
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