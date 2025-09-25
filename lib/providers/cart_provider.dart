import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, int> _items = {}; // productId -> qty
  final Map<String, Product> _productById = {};

  Map<String, int> get items => _items;
  double get total => _items.entries.fold(0, (sum, e) => sum + (_productById[e.key]?.price ?? 0) * e.value);

  void add(Product p, {int qty = 1}) {
    _productById[p.id] = p;
    _items.update(p.id, (v) => v + qty, ifAbsent: () => qty);
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    _productById.remove(productId);
    notifyListeners();
  }

  void setQty(String productId, int qty) {
    if (qty <= 0) {
      remove(productId);
    } else {
      _items[productId] = qty;
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    _productById.clear();
    notifyListeners();
  }

  Product? getProduct(String id) => _productById[id];
}
