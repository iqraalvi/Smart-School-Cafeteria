import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderHistoryScreen extends StatelessWidget {
  final String childId;

  const OrderHistoryScreen({
    super.key,
    required this.childId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History"),
        backgroundColor: Colors.green,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .where(
          "childId",
          isEqualTo: childId,
        )
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                "No Orders Found",
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,

            itemBuilder: (context, index) {

              final order = orders[index];

              final items =
              List<String>.from(
                order['items'] ?? [],
              );

              return Card(
                margin:
                const EdgeInsets.all(10),

                child: ListTile(
                  leading: const Icon(
                    Icons.fastfood,
                    color: Colors.green,
                  ),

                  title: Text(
                    items.join(", "),
                  ),

                  subtitle: Text(
                    order['status'],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}