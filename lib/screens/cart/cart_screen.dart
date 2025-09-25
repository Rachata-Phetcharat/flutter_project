import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  String _price(num v) => '\$${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final ids = cart.items.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ตะกร้าสินค้า'),
        actions: [
          if (ids.isNotEmpty)
            IconButton(
              tooltip: 'ลบทั้งหมด',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('ลบสินค้าทั้งหมด?'),
                    content:
                        const Text('คุณต้องการลบสินค้าทั้งหมดในตะกร้าหรือไม่'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('ยกเลิก'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          context.read<CartProvider>().clear();
                          Navigator.pop(context);
                        },
                        child: const Text('ลบทั้งหมด'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ids.isEmpty
          ? _EmptyCart(
              onShop: () => Navigator.pushReplacementNamed(context, '/home'),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    itemCount: ids.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final id = ids[i];
                      final qty = cart.items[id]!;
                      final p = cart.getProduct(id);

                      return Dismissible(
                        key: ValueKey('cart-$id'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade400,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) =>
                            context.read<CartProvider>().remove(id),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // รูปสินค้า
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox(
                                    width: 76,
                                    height: 76,
                                    child: (p?.imageUrl ?? '').isEmpty
                                        ? Image.asset(
                                            'assets/images/ui_shop_mock.png',
                                            fit: BoxFit.cover)
                                        : Image.network(p!.imageUrl,
                                            fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // ข้อมูล + ตัวปรับจำนวน
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p?.name ?? 'Unknown',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _price(p?.price ?? 0),
                                        style: const TextStyle(
                                          color: Color(0xFFFFB300),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          _QtyButton(
                                            icon: Icons.remove_circle_outline,
                                            onTap: () => context
                                                .read<CartProvider>()
                                                .setQty(id, qty - 1),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10),
                                            child: Text('$qty',
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                          ),
                                          _QtyButton(
                                            icon: Icons.add_circle_outline,
                                            onTap: () => context
                                                .read<CartProvider>()
                                                .setQty(id, qty + 1),
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            tooltip: 'ลบสินค้า',
                                            onPressed: () => context
                                                .read<CartProvider>()
                                                .remove(id),
                                            icon: const Icon(
                                                Icons.delete_outline),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // แถบสรุปราคา + ปุ่ม Checkout (ติดล่าง)
                _BottomSummary(
                  subtotal: cart.total,
                  shipping: 0, // จะเพิ่มเป็นค่าส่งจริงภายหลังได้
                  onCheckout: () {
                    // TODO: ไปหน้าเช็คเอาต์จริง
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Checkout pressed')),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F6FF),
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}

class _BottomSummary extends StatelessWidget {
  final double subtotal;
  final double shipping;
  final VoidCallback onCheckout;

  const _BottomSummary({
    required this.subtotal,
    required this.shipping,
    required this.onCheckout,
  });

  String _price(num v) => '\$${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final total = subtotal + shipping;
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row('ยอดสินค้า', _price(subtotal)),
          const SizedBox(height: 6),
          _row('ค่าส่ง', _price(shipping)),
          const Divider(height: 18),
          _row('ยอดสุทธิ', _price(total), bold: true),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCheckout,
              child: const Text('Checkout'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 15,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
        Text(value,
            style: TextStyle(
                fontSize: 17,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  final VoidCallback onShop;
  const _EmptyCart({required this.onShop});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_bag_outlined,
                size: 96, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('ตะกร้าของคุณยังว่างเปล่า',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('เริ่มเลือกสินค้าจากหน้าแรกแล้วเพิ่มลงตะกร้าได้เลย'),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onShop,
                child: const Text('ไปหน้าแรก'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
