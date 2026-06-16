import 'package:flutter/material.dart';

import '../models/product.dart';

class Exercise16 extends StatefulWidget {
  const Exercise16({super.key});

  @override
  State<Exercise16> createState() => _Exercise16State();
}

class _Exercise16State extends State<Exercise16> {
  bool loading = true;
  List<Product> cart = [];

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      cart = [
        Product(1, 'Smartphone', 750000, 1),
        Product(2, 'Headphones', 120000, 2),
      ];
      loading = false;
    });
  }

  double cartTotal() => cart.fold(0.0, (sum, product) => sum + product.total());

  void addProduct() {
    setState(() {
      cart.add(Product(cart.length + 1, 'Accessory ${cart.length + 1}', 50000, 1));
    });
  }

  void removeProduct() {
    if (cart.isNotEmpty) {
      setState(() {
        cart.removeLast();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 16"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final Product item = cart[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(item.name),
                          subtitle: Text('Price: ${item.price} | Qty: ${item.quantity}'),
                          trailing: Text(item.total().toStringAsFixed(0)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Cart Total: ${cartTotal().toStringAsFixed(0)} VND',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: addProduct,
                              child: const Text('Add product'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: removeProduct,
                              child: const Text('Remove product'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
