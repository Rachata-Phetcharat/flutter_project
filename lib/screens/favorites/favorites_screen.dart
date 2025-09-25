import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../models/product.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final list = fav.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการโปรด'),
        actions: [
          if (list.isNotEmpty)
            IconButton(
              tooltip: 'ลบทั้งหมด',
              onPressed: () => _confirmClear(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: list.isEmpty
          ? _EmptyState(
              onBrowse: () => Navigator.pushReplacementNamed(context, '/home'))
          : Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                itemCount: list.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .74,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (_, i) {
                  final p = list[i];
                  return _FavCard(product: p);
                },
              ),
            ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ลบรายการโปรดทั้งหมด?'),
        content: const Text('คุณต้องการลบสินค้าทั้งหมดออกจากรายการโปรดหรือไม่'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ยกเลิก')),
          ElevatedButton(
            onPressed: () {
              context.read<FavoritesProvider>().clear();
              Navigator.pop(context);
            },
            child: const Text('ลบทั้งหมด'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onBrowse;
  const _EmptyState({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border, size: 88, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('ยังไม่มีรายการโปรด',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('กดไอคอนหัวใจบนสินค้าที่คุณชอบเพื่อบันทึกไว้ดูภายหลัง'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: onBrowse,
                  child: const Text('เริ่มเลือกซื้อสินค้า')),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final Product product;
  const _FavCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final inFav = fav.isFav(product.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, '/product', arguments: product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // รูปสินค้า
            AspectRatio(
              aspectRatio: 1.1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: product.imageUrl.isEmpty
                        ? Image.asset('assets/images/ui_shop_mock.png',
                            fit: BoxFit.cover)
                        : Image.network(product.imageUrl, fit: BoxFit.cover),
                  ),
                  // ปุ่มลบ/สลับรายการโปรด
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Material(
                      color: Colors.white.withOpacity(.9),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: inFav
                            ? 'นำออกจากรายการโปรด'
                            : 'บันทึกเป็นรายการโปรด',
                        icon: Icon(
                            inFav ? Icons.favorite : Icons.favorite_border,
                            color: inFav ? Colors.red : Colors.black54),
                        onPressed: () =>
                            context.read<FavoritesProvider>().toggle(product),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ชื่อ + ราคา + ปุ่มใส่ตะกร้า
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Text(product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Color(0xFFFFB300), fontWeight: FontWeight.bold)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<CartProvider>().add(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('เพิ่มลงตะกร้าแล้ว')));
                  },
                  icon: const Icon(Icons.add_shopping_cart),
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
