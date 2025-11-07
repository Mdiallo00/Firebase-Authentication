import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<Map<String, dynamic>> _calculateStats() async {
    final snapshot = await FirebaseFirestore.instance.collection('items').get();
    final items = snapshot.docs
        .map((doc) => Item.fromMap(doc.id, doc.data()))
        .toList();

    final totalItems = items.length;
    final totalValue = items.fold<double>(
        0, (sum, item) => sum + (item.quantity * item.price));
    final outOfStock =
        items.where((item) => item.quantity == 0).toList();

    return {
      'totalItems': totalItems,
      'totalValue': totalValue,
      'outOfStock': outOfStock,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Dashboard')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _calculateStats(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          final totalItems = data['totalItems'] as int;
          final totalValue = data['totalValue'] as double;
          final outOfStock = data['outOfStock'] as List<Item>;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Card(
                  child: ListTile(
                    title: const Text('Total Items'),
                    trailing: Text('$totalItems'),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: const Text('Total Inventory Value'),
                    trailing: Text('\$${totalValue.toStringAsFixed(2)}'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Out of Stock Items:',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (outOfStock.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('None ✅')),
                ...outOfStock.map(
                  (item) => ListTile(
                    title: Text(item.name),
                    subtitle: Text(item.category),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
