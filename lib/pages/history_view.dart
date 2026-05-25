import 'package:api_test/app_theme.dart';
import 'package:api_test/model/imat/order.dart';
import 'package:api_test/model/imat_data_handler.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:api_test/model/imat/shopping_item.dart';
import 'package:api_test/model/imat/product.dart';

// Stateful eftersom man behöver komma ihåg vilken order som är vald
// När den valda ordern ändras så ritas gränssnittet om pga
// anropet till setState
class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  Order? _selectedOrder;

  @override
  Widget build(BuildContext context) {
    // Provider.of eftersom denna vy inte behöver veta något om
    // ändringar i iMats data. Den visar bara det som finns nu
    var iMat = Provider.of<ImatDataHandler>(context, listen: false);

    // Hämta datan som ska visas
    var orders = iMat.orders;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: (_selectedOrder != null) ? _orderDetails(_selectedOrder) : ListView(
                children: [for (var i = 0; i < orders.length; i++)
                  ...[
                    SizedBox(height: 8), // padding
                    _buildOrderCard(context, orders[i], _selectOrder),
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
        const Icon(Icons.history,
          color: AppTheme.textPrimary,
          size: 28,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text('Min Historik',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => {
            if (_selectedOrder != null) {
              setState(() {
                _selectedOrder = null;
              })
            } else {
              Navigator.pop(context)
            }
          },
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

  Widget _buildOrderCard(BuildContext context, Order order, Function onTap) {
    return GestureDetector(
      onTap: () => _selectOrder(order),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.border,
            width: 1.5,
          ),
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(" beställningsnummer: ${order.orderNumber} datum: ${_formatDateTime(order.date)} total summa: ${order.getTotal().toStringAsFixed(2)} kr", 
              style: const TextStyle(fontSize: 16, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
            ),
          ])),
        ]),
      ),
    );
  }

  Widget _buildProductCard(ImatDataHandler iMat, ShoppingItem item) {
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
          child: SizedBox(width: 80, height: 80, child: iMat.getImage(item.product)),
        ),
        SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.product.name, 
            style: const TextStyle(fontSize: 16, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 4),
          Text("${item.amount.toStringAsFixed(2)}x ${item.product.price.toStringAsFixed(2)} ${item.product.unit}"),
        ])),
      ]),
    );
  }

  _selectOrder(Order order) {
    setState(() {
      //dbugPrint('select order ${order.orderNumber}');
      _selectedOrder = order;
    });
  }

  // This uses the package intl
  String _formatDateTime(DateTime dt) {
    final formatter = DateFormat('yyyy-MM-dd, HH:mm');
    return formatter.format(dt);
  }

  // THe view to the right.
  // When the history is shown the first time
  // order will be null.
  // In the null case the function returns SizedBox.shrink()
  // which is a what to use to create an empty widget.
  Widget _orderDetails(Order? order) {
    if (order != null) {
      var iMat = Provider.of<ImatDataHandler>(context, listen: false);
      return Column(
        children: [
          Text(
            'Beställningsnummer: ${order.orderNumber}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: AppTheme.paddingSmall),
          for (final item in order.items)
            ...[
              _buildProductCard(iMat, item),
              SizedBox(height: 8),
            ],
          SizedBox(height: AppTheme.paddingSmall),
          Text(
            'Totalt: ${order.getTotal().toStringAsFixed(2)} kr',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      );
    }
    return SizedBox.shrink();
  }
}
