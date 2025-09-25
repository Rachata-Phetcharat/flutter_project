import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? size;
  String? color;

  @override
  Widget build(BuildContext context) {
    final Product p = ModalRoute.of(context)!.settings.arguments as Product;
    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: p.imageUrl.isEmpty ? Image.asset('assets/images/ui_shop_mock.png', fit: BoxFit.cover) : Image.network(p.imageUrl, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                Text("\$${p.price.toStringAsFixed(2)}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFFB300))),
              ],
            ),
            const SizedBox(height: 12),
            Text(p.description),
            const SizedBox(height: 16),
            if (p.sizes.isNotEmpty) Wrap(
              spacing: 8,
              children: p.sizes.map((s) => ChoiceChip(label: Text(s), selected: size==s, onSelected: (_) => setState(() => size=s))).toList(),
            ),
            const SizedBox(height: 12),
            if (p.colors.isNotEmpty) Wrap(
              spacing: 8,
              children: p.colors.map((c) {
                final sel = color==c;
                return ChoiceChip(
                  label: Text(''),
                  avatar: CircleAvatar(backgroundColor: Color(int.parse('0xFF${c.substring(1)}'))),
                  selected: sel,
                  onSelected: (_) => setState(() => color=c),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.read<CartProvider>().add(p);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
                },
                child: const Text('Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
