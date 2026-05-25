import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/credit_card.dart';
import 'package:api_test/model/imat/customer.dart';
import 'package:api_test/model/imat/order.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat/user.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:api_test/util/order_sort.dart';
import 'package:api_test/widgets/imat_slide_panel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Profile panel matching React `ProfileScreen`, backed by [ImatDataHandler].
class AccountView extends StatefulWidget {
  const AccountView({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<AccountView> createState() => _AccountViewState();
}

enum _ProfileTab { account, history }

class _AccountViewState extends State<AccountView> {
  final ScrollController _scrollController = ScrollController();
  _ProfileTab _tab = _ProfileTab.account;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final handler = context.watch<ImatDataHandler>();
    final customer = handler.getCustomer();
    final card = handler.getCreditCard();
    final orders = ordersNewestFirst(handler.orders);
    final hasAddress = customer.address.isNotEmpty;
    final hasPayment = card.cardNumber.isNotEmpty;

    return ImatSlidePanel(
      title: 'Min profil',
      icon: Icons.person,
      onClose: widget.onClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logga ut',
                  style: TextStyle(fontSize: 18),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.rose,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(
              children: [
                Expanded(
                  child: _ProfileTabButton(
                    label: 'Kontoinformation',
                    selected: _tab == _ProfileTab.account,
                    onTap: () => setState(() => _tab = _ProfileTab.account),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProfileTabButton(
                    label: 'Köphistorik',
                    selected: _tab == _ProfileTab.history,
                    onTap: () => setState(() => _tab = _ProfileTab.history),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: _tab == _ProfileTab.account
                    ? _buildAccountSections(
                        customer,
                        card,
                        hasAddress,
                        hasPayment,
                      )
                    : _buildPurchaseHistory(handler, orders),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSections(
    Customer customer,
    CreditCard card,
    bool hasAddress,
    bool hasPayment,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
            _sectionCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppTheme.sidebar,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: AppTheme.header,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${customer.firstName} ${customer.lastName}'.trim(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          customer.email,
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        if (customer.mobilePhoneNumber.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone,
                                size: 16,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                customer.mobilePhoneNumber,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    icon: Icons.location_on,
                    iconColor: AppTheme.green,
                    title: 'Leveransadress',
                  ),
                  const SizedBox(height: 12),
                  if (hasAddress)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.address,
                            style: const TextStyle(
                              fontSize: 20,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '${customer.postCode} ${customer.postAddress}',
                            style: const TextStyle(
                              fontSize: 20,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const Text(
                      'Ingen adress sparad',
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.header,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _showChangeAddressDialog,
                    child: const Text(
                      'Ändra adress',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    icon: Icons.credit_card,
                    iconColor: AppTheme.header,
                    title: 'Betalningssätt',
                  ),
                  const SizedBox(height: 12),
                  if (hasPayment)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '💳 ${card.cardType.isNotEmpty ? card.cardType : "Kort"} ••••${card.cardNumber.length >= 4 ? card.cardNumber.substring(card.cardNumber.length - 4) : card.cardNumber}',
                            style: const TextStyle(
                              fontSize: 20,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'Giltig ${card.validMonth}/${card.validYear}',
                            style: const TextStyle(
                              fontSize: 18,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const Text(
                      'Inga betaluppgifter sparade',
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.header,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _showChangePaymentMethodDialog,
                    child: const Text(
                      'Ändra betalmetod',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _buildPurchaseHistory(ImatDataHandler handler, List<Order> orders) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.history,
            iconColor: AppTheme.yellow,
            title: 'Tidigare köp',
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            const Text(
              'Inga tidigare köp',
              style: TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: AppTheme.textMuted,
              ),
            )
          else
            ...orders.map(
              (order) => _OrderCard(
                order: order,
                onReorder: () => _reorder(handler, order),
              ),
            ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    final handler = context.read<ImatDataHandler>();
    handler.setUser(User('', ''));
    handler.setCustomer(
      Customer('', '', '', '', '', '', '', ''),
    );
    widget.onClose();
  }

  void _reorder(ImatDataHandler iMat, Order order) {
    for (final item in order.items) {
      iMat.shoppingCartAdd(
        ShoppingItem(item.product, amount: item.amount),
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produkter lades till i varukorgen')),
    );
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
              decoration:
                  const InputDecoration(labelText: 'Korttyp (t.ex. Visa)'),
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

class _OrderCard extends StatefulWidget {
  const _OrderCard({required this.order, required this.onReorder});

  final Order order;
  final VoidCallback onReorder;

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final dateStr = DateFormat('yyyy-MM-dd').format(order.date);
    final timeStr = DateFormat('HH:mm').format(order.date);
    final itemCount = order.items.length;
    final productLabel = itemCount == 1 ? 'produkt' : 'produkter';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dateStr kl $timeStr',
                      style: const TextStyle(
                        fontSize: 20,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '$itemCount $productLabel',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Totalt',
                    style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  Text(
                    '${order.getTotal().toStringAsFixed(2)} kr',
                    style: const TextStyle(
                      fontSize: 24,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              color: AppTheme.header,
            ),
            label: Text(
              _expanded ? 'Dölj detaljer' : 'Visa detaljer',
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.header,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.zero,
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 24, color: AppTheme.border),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.amount.toInt()} × ${item.product.name}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${(item.product.price * item.amount).toStringAsFixed(2)} kr',
                      style: const TextStyle(
                        fontSize: 18,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: widget.onReorder,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text(
                'Beställ igen',
                style: TextStyle(fontSize: 20),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Widget _sectionCard({required Widget child}) {
  return Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppTheme.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.border, width: 2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class _ProfileTabButton extends StatelessWidget {
  const _ProfileTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.header : AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppTheme.header : AppTheme.border,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _sectionTitle({
  required IconData icon,
  required Color iconColor,
  required String title,
}) {
  return Row(
    children: [
      Icon(icon, size: 28, color: iconColor),
      const SizedBox(width: 12),
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: AppTheme.textPrimary,
        ),
      ),
    ],
  );
}
