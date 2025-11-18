import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Custom colors for status chips (Optional, based on previous context)
const Color kPending = Colors.orange;
const Color kProcessing = Colors.blue;
const Color kShipped = Colors.deepPurple;
const Color kDelivered = Colors.green;
const Color kCancelled = Colors.red;
const Color kDefaultChip = Colors.grey;


class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  // 1. Get an instance of Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 2. This is the function that updates the status in Firestore
  Future<void> _updateOrderStatus(String orderId, String newStatus, String userId) async {

    try {
      // 3. Find the document and update the 'status' field
      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus,
      });
      // 3. --- ADD THIS NEW LOGIC ---
      //    Create a new notification document
      await _firestore.collection('notifications').add({
        'userId': userId, // 4. The user this notification is for
        'title': 'Order Status Updated',
        'body': 'Your order ($orderId) has been updated to "$newStatus".',
        'orderId': orderId,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false, // 5. Mark it as unread
      });
      // --- END OF NEW LOGIC ---

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order status updated!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  // 4. This function shows the update dialog
  void _showStatusDialog(String orderId, String currentStatus, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        // 5. A list of all possible statuses
        const statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];

        return AlertDialog(
          title: const Text('Update Order Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min, // Make the dialog small
            children: statuses.map((status) {
              // 6. Create a button for each status
              return ListTile(
                title: Text(status),
                // 7. Show a checkmark next to the current status
                trailing: currentStatus == status ? const Icon(Icons.check) : null,
                onTap: () {
                  // 8. When tapped:
                  _updateOrderStatus(orderId, status, userId);
                  Navigator.of(dialogContext).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
      ),
      // 1. Use a StreamBuilder to get all orders
      body: StreamBuilder<QuerySnapshot>(
        // 2. This is our query
        stream: _firestore
            .collection('orders')
            .orderBy('createdAt', descending: true) // Newest first
            .snapshots(),

        builder: (context, snapshot) {
          // 3. Handle all states: loading, error, empty
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }

          // 4. We have the orders!
          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final orderData = order.data() as Map<String, dynamic>;

              // 5. Format the date (same as OrderCard)
              final Timestamp? timestamp = orderData['createdAt'];
              final String formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yyyy hh:mm a').format(timestamp.toDate())
                  : 'No date';

              // Safely extract the totalPrice.
              final double totalPrice = (orderData['totalPrice'] as num?)?.toDouble() ?? 0.0;

              // 6. Get the current status and user ID
              final String status = orderData['status'] ?? 'Unknown';
              final String userId = orderData['userId'] ?? 'Unknown User';

              // >>> START REFINED AND ROBUST PAYMENT IDENTIFICATION LOGIC <<<
              // Safely cast to string, convert to lowercase, and remove leading/trailing spaces
              final String rawPaymentMethod = (orderData['paymentMethod'] as String?)?.toLowerCase().trim() ?? 'unknown';
              final String selectedBank = (orderData['selectedBank'] as String?)?.trim() ?? '';

              String paymentDetail;

              // Use .contains() for more resilient matching against potential spelling/casing issues
              if (rawPaymentMethod.contains('cash') || rawPaymentMethod.contains('cod')) {
                paymentDetail = 'Cash on Delivery (COD)';
              } else if (rawPaymentMethod.contains('gcash')) {
                paymentDetail = 'GCash';
              } else if (rawPaymentMethod.contains('bank') && selectedBank.isNotEmpty) {
                // Bank Transfer with the selected bank name
                paymentDetail = 'Bank Transfer ($selectedBank)';
              } else if (rawPaymentMethod.contains('card')) {
                paymentDetail = 'Credit/Debit Card';
              } else {
                // Fallback for unknown or incomplete data
                paymentDetail = 'Unknown Payment Method: ${rawPaymentMethod.toUpperCase()}';
              }
              // >>> END REFINED AND ROBUST PAYMENT IDENTIFICATION LOGIC <<<

              // 7. Build a Card for each order
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  title: Text(
                    'Order ID: ${order.id}', // Show the doc ID
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  subtitle: Text(
                    // Now using three lines: User, Payment Method, Total/Date
                      'User: $userId\n'
                          'Payment: $paymentDetail\n' // The refined payment detail
                          'Total: ₱${totalPrice.toStringAsFixed(2)} | Date: $formattedDate'
                  ),
                  isThreeLine: true, // Set to true to accommodate the three lines of text

                  // 8. Show the status with a colored chip
                  trailing: Chip(
                    label: Text(
                      status,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor:
                    status == 'Pending' ? kPending :
                    status == 'Processing' ? kProcessing :
                    status == 'Shipped' ? kShipped :
                    status == 'Delivered' ? kDelivered :
                    status == 'Cancelled' ? kCancelled : kDefaultChip,
                  ),

                  // 9. On tap, show our update dialog
                  onTap: () {
                    // 3. PASS userId from the order data to our dialog
                    _showStatusDialog(order.id, status, userId);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}