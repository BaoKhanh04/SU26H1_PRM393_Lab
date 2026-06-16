import 'package:flutter/material.dart';

import '../models/product.dart';

class Exercise12 extends StatelessWidget {
  const Exercise12({super.key});

  @override
  Widget build(BuildContext context) {

    Product p = Product(
      1,
      "Laptop",
      1000,
      2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Exercise 12"),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Text(
              "Product: ${p.name}",
              style: const TextStyle(fontSize: 30),
            ),

            Text(
              "Price: ${p.price}",
              style: const TextStyle(fontSize: 30),
            ),

            Text(
              "Quantity: ${p.quantity}",
              style: const TextStyle(fontSize: 30),
            ),

            Text(
              "Total: ${p.total()}",
              style: const TextStyle(fontSize: 35),
            ),
          ],
        ),
      ),
    );
  }
}