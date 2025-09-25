import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onBuy;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== รูปสินค้า =====
            AspectRatio(
              aspectRatio: 1.1,
              child: product.imageUrl.isEmpty
                  ? Image.asset(
                      'assets/images/ui_shop_mock.png',
                      fit: BoxFit.cover,
                    )
                  : Image.network(product.imageUrl, fit: BoxFit.cover),
            ),

            // ===== ชื่อสินค้า =====
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),

            // ===== ราคา =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFFFFB300),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const Spacer(),

            // ===== ปุ่มใส่ตะกร้า =====
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onBuy,
                  icon: const Icon(Icons.add_shopping_cart, size: 18),
                  label: const Text('ใส่ตะกร้า'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
