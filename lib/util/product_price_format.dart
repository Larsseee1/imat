import 'package:api_test/model/imat/product.dart';

/// Formats product price as e.g. `24.90 kr/kg` or `18.90 kr/förp`.
String formatProductPrice(Product product) {
  return '${product.price.toStringAsFixed(2)} ${_priceSuffix(product.unit)}';
}

String _priceSuffix(String unit) {
  final u = unit.toLowerCase().trim();

  if (u.contains('kg')) return 'kr/kg';
  if (u.contains('förp')) return 'kr/förp';
  if (u == 'st' || u.contains('styck')) return 'kr/st';
  if (u.contains('liter') || u == 'l') return 'kr/l';
  if (u.contains('påse')) return 'kr/påse';

  final stripped = u.replaceAll(RegExp(r'^[\d.,\s]+'), '').trim();
  if (stripped.isEmpty) return 'kr';
  if (stripped.startsWith('kr')) return stripped;
  return 'kr/$stripped';
}
