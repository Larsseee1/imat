import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:api_test/pages/history_view.dart';
import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:intl/intl.dart';
import 'package:api_test/model/imat/order.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}


class _AccountViewState extends State<AccountView> {
  Order? _selectedOrder;
  Widget build(BuildContext context) {
    final handler = context.watch<ImatDataHandler>();
    final customer = handler.getCustomer();
  

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildActionButtons(context),
                    const SizedBox(height: 24),
                    _buildUserCard(customer),
                    const SizedBox(height: 20),
                    _buildAddressCard(customer),
                    const SizedBox(height: 20),
                    _buildPaymentCard(customer),
                    const SizedBox(height: 20),
                    _buildOrderHistory(context),
                  ],
                ),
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
        horizontal: 24,
        vertical: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFDFAF4),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFD4C9B5),
            width: 2,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(
                Icons.person,
                size: 34,
                color: Color(0xFF1B4F7C),
              ),
              SizedBox(width: 12),
              Text(
                'Min profil',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1C1C2E),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFD4C9B5),
              foregroundColor: const Color(0xFF1C1C2E),
            ),
          ),
        ],
      ),
    );
  }

    Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Tillbaka till handlande',
                style: TextStyle(fontSize: 18),
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3A7D55),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              // Reuse existing logout logic here
            },
            icon: const Icon(Icons.logout),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Logga ut',
                style: TextStyle(fontSize: 18),
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC8304E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }
    Widget _buildUserCard(dynamic customer) {
    return _sectionCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFD6E8F5),
            ),
            child: const Icon(
              Icons.person,
              size: 42,
              color: Color(0xFF1B4F7C),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${customer.firstName} ${customer.lastName}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C2E),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  customer.email,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF5A5A6E),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      size: 18,
                      color: Color(0xFF5A5A6E),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      customer.mobilePhoneNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF5A5A6E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
   Widget _buildAddressCard(dynamic customer) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.location_on,
            iconColor: const Color(0xFF3A7D55),
            title: 'Leveransadress',
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F0E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.address,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xFF1C1C2E),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${customer.postCode} ${customer.postAddress}',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF1C1C2E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
   Widget _buildPaymentCard(dynamic customer) {
  return _sectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          icon: Icons.credit_card,
          iconColor: const Color(0xFF1B4F7C),
          title: 'Betalningssätt',
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F0E8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kortuppgifter sparas säkert',
                style: TextStyle(
                  fontSize: 20,
                  color: Color(0xFF1C1C2E),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Betalning hanteras vid checkout',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF5A5A6E),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
   Widget _buildOrderHistory(BuildContext context) {
  var iMat = Provider.of<ImatDataHandler>(context, listen: false);
  var orders = iMat.orders;

  return _sectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          icon: Icons.history,
          iconColor: const Color(0xFFE6A820),
          title: 'Tidigare köp',
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F0E8),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // LISTA
              SizedBox(
                width: 250,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];

                    return ListTile(
                      selected: _selectedOrder == order,
                      onTap: () {
                        setState(() {
                          _selectedOrder = order;
                        });
                      },
                      title: Text('Order ${order.orderNumber}'),
                      subtitle: Text(
                        DateFormat('yyyy-MM-dd, HH:mm')
                            .format(order.date),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 20),

              // DETALJER
              Expanded(
                child: _selectedOrder == null
                    ? const Text(
                        'Ingen order vald ännu',
                        style: TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF5A5A6E),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order ${_selectedOrder!.orderNumber}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall,
                          ),
                          const SizedBox(height: 12),

                          ..._selectedOrder!.items.map(
                            (item) => Text(
                              '${item.product.name}, ${item.amount}',
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Totalt: ${_selectedOrder!.getTotal().toStringAsFixed(2)} kr',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

 Widget _sectionCard({required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFFFDFAF4),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: const Color(0xFFD4C9B5),
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

Widget _sectionTitle({
  required IconData icon,
  required Color iconColor,
  required String title,
}) {
  return Row(
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          size: 28,
          color: iconColor,
        ),
      ),
      const SizedBox(width: 14),
      Text(
        title,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1C1C2E),
        ),
      ),
    ],
  );
}
}
       