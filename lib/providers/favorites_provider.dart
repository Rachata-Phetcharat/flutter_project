import 'package:flutter/foundation.dart';
import '/models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final Map<String, Product> _items = {}; // productId -> Product

  List<Product> get items => _items.values.toList(growable: false);
  bool isFav(String productId) => _items.containsKey(productId);

  void toggle(Product p) {
    if (isFav(p.id)) {
      _items.remove(p.id);
    } else {
      _items[p.id] = p;
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
