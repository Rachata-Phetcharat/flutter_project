import 'package:flutter/material.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: ListView.builder(
        itemCount: 5, // mock
        itemBuilder: (context, i) {
          return ListTile(
            leading: const Icon(Icons.receipt_long),
            title: Text('Order #${i + 1}'),
            subtitle: const Text('Status: Delivered'),
            trailing: const Text('\$199'),
          );
        },
      ),
    );
  }
}
