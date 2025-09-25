import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/product_service.dart';
import '../../models/product.dart';
import '../../widgets/product_card.dart';
import '../../providers/cart_provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _svc = ProductService();
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = _svc.fetchFeatured().then((list) {
      if (list.isEmpty) {
        // fallback mock
        return [
          Product(
              id: 'xwing',
              name: 'X-wing Model',
              description: 'T-65B X-wing starfighter scale model.',
              price: 69.00,
              imageUrl: 'https://i.imgur.com/3aXQd5a.png',
              colors: ['#FFB300', '#2F7DE0'],
              sizes: ['S', 'M', 'L', 'XL'],
              category: 'Model'),
          Product(
              id: 'saber',
              name: 'Lightsaber (Blue)',
              description: 'Jedi training saber - safe LED replica.',
              price: 450.00,
              imageUrl: 'https://i.imgur.com/2qQjC8J.png',
              colors: ['#2F7DE0', '#FFB300'],
              sizes: ['M'],
              category: 'Gadgets'),
          Product(
              id: 'grogu',
              name: 'Grogu Plush',
              description: 'Adorable Grogu plush companion.',
              price: 39.50,
              imageUrl: 'https://i.imgur.com/cM4g8Rg.png',
              colors: ['#43A047'],
              sizes: ['One'],
              category: 'Toys'),
          Product(
              id: 'helmet',
              name: 'Mandalorian Helmet',
              description: 'Collector-grade helmet prop.',
              price: 395.00,
              imageUrl: 'https://i.imgur.com/Rnqg1mC.png',
              colors: ['#7FB3FF'],
              sizes: ['L'],
              category: 'Props'),
        ];
      }
      return list;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Shop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, '/search'),
            tooltip: 'ค้นหา',
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
            tooltip: 'รายการโปรด',
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: () => Navigator.pushNamed(context, '/cart'),
                tooltip: 'ตะกร้า',
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: FutureBuilder<List<Product>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final products = snap.data!;
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return ProductCard(
                  product: p,
                  onTap: () =>
                      Navigator.pushNamed(context, '/product', arguments: p),
                  onBuy: () {
                    context.read<CartProvider>().add(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to cart')),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
