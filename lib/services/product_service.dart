import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final _col = FirebaseFirestore.instance.collection('products');

  Future<List<Product>> fetchFeatured() async {
    final qs = await _col.limit(20).get();
    return qs.docs.map((d) => Product.fromMap(d.id, d.data())).toList();
  }

  Future<Product?> getById(String id) async {
    final ds = await _col.doc(id).get();
    if (!ds.exists) return null;
    return Product.fromMap(ds.id, ds.data()!);
  }
}
