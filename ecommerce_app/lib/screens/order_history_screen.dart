import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/widgets/order_card.dart';

// Custom colors defined here for completeness
const Color kRichBlack = Color(0xFF222831);
const Color kPrimary = Color(0xFF00ADB5);
const Color kSecondary = Color(0xFF393E46);

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  // Helper function to safely convert a dynamic number (int or double) to double
  double _convertToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) {
      return value.toDouble();
    }
    if (value is double) {
      return value;
    }
    // Fallback if the value is neither int nor double (e.g., a string or map)
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Order History', style: TextStyle(color: Colors.white)),
          backgroundColor: kRichBlack,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              'You must be signed in to view your order history.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    // Fetch orders for the current user, ordered by creation date
    final Stream<QuerySnapshot> ordersStream = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History', style: TextStyle(color: Colors.white)),
        backgroundColor: kRichBlack,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error loading orders: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: kSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No past orders found.',
                    style: TextStyle(fontSize: 18, color: kSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Time to start shopping!',
                    style: TextStyle(fontSize: 14, color: kSecondary.withOpacity(0.7)),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final orderDoc = orders[index];
              final Map<String, dynamic> rawOrderData = orderDoc.data() as Map<String, dynamic>;

              // Create a mutable copy of the data for processing
              final Map<String, dynamic> processedOrderData = Map.from(rawOrderData);

              // CRITICAL FIX: Explicitly convert known integer fields to double
              // where the OrderCard expects a double (e.g., prices).
              // We assume 'totalPrice' is the field causing the issue.
              if (processedOrderData.containsKey('totalPrice')) {
                processedOrderData['totalPrice'] = _convertToDouble(processedOrderData['totalPrice']);
              }

              // If you also have a 'shippingCost' field in OrderCard that expects a double:
              // if (processedOrderData.containsKey('shippingCost')) {
              //     processedOrderData['shippingCost'] = _convertToDouble(processedOrderData['shippingCost']);
              // }

              // Add the Firestore document ID to the map
              processedOrderData['id'] = orderDoc.id;

              return OrderCard(orderData: processedOrderData);
            },
          );
        },
      ),
    );
  }
}