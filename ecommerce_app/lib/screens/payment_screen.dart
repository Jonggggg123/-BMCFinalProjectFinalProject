import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/order_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 1. An enum to represent our different payment methods
// CHANGED: 'card' is replaced with 'cod'
enum PaymentMethod { cod, gcash, bank }

class PaymentScreen extends StatefulWidget {
  // 2. We need to know the total amount to be paid
  final double totalAmount;

  // 3. The constructor will require this amount
  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // 4. State variables to track selection and loading
  // CHANGED: Default is now 'cod'
  PaymentMethod _selectedMethod = PaymentMethod.cod;
  bool _isLoading = false;

  // NEW: Bank transfer options and selection
  final List<String> _bankOptions = [
    'BDO Unibank',
    'Bank of the Philippine Islands (BPI)',
    'Metrobank',
    'Land Bank of the Philippines (LBP)',
    'Security Bank',
    'Union Bank of the Philippines',
  ];
  // Default to the first bank
  String _selectedBank = 'BDO Unibank';

  Future<void> _processPayment() async {
    // 1. Start loading spinner on the button
    setState(() {
      _isLoading = true;
    });

    // Optional: Log the selected method/bank for debugging/analytics
    if (_selectedMethod == PaymentMethod.bank) {
      print('Processing payment via Bank Transfer: $_selectedBank');
    } else if (_selectedMethod == PaymentMethod.cod) {
      print('Processing payment via Cash on Delivery (COD)');
    } else {
      print('Processing payment via $_selectedMethod');
    }

    try {
      // 2. --- THIS IS OUR MOCK API CALL ---
      //    We just wait for 3 seconds to simulate a network request
      await Future.delayed(const Duration(seconds: 3));

      // 3. If the "payment" is "successful"
      final cartProvider = Provider.of<CartProvider>(context, listen: false);

      // --- NEW: Extract and pass payment details for storage ---
      final String paymentMethodString = _selectedMethod.toString().split('.').last; // Extracts 'cod', 'gcash', or 'bank'
      final String bankDetails = _selectedMethod == PaymentMethod.bank ? _selectedBank : '';
      // --------------------------------------------------------

      // 4. Call the functions to place and clear the order
      // NOTE: Assuming cartProvider.placeOrder() has been updated to accept these named parameters
      await cartProvider.placeOrder(
        paymentMethod: paymentMethodString,
        selectedBank: bankDetails,
      );
      await cartProvider.clearCart();

      // 5. If successful, navigate to success screen
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      // 6. Handle any errors from placing the order
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    } finally {
      // 7. ALWAYS stop loading, even if an error occurred
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Use the Philippine Peso sign (₱)
    final String formattedTotal = '₱${widget.totalAmount.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 2. Show the total amount
            Text(
              'Total Amount:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              formattedTotal,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple),
            ),
            const SizedBox(height: 24),
            const Divider(),

            // 3. Payment method selection
            Text(
              'Select Payment Method:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // 4. RadioListTile for Cash on Delivery (Replaced Card)
            RadioListTile<PaymentMethod>(
              title: const Text('Cash on Delivery (COD)'), // CHANGED Text
              secondary: const Icon(Icons.money), // CHANGED Icon
              value: PaymentMethod.cod, // CHANGED Value
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),

            // 5. RadioListTile for GCash
            RadioListTile<PaymentMethod>(
              title: const Text('GCash'),
              // We use a generic icon, but you could add a real logo here
              secondary: const Icon(Icons.phone_android),
              value: PaymentMethod.gcash,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),

            // 6. RadioListTile for Bank Transfer
            RadioListTile<PaymentMethod>(
              title: const Text('Bank Transfer'),
              secondary: const Icon(Icons.account_balance),
              value: PaymentMethod.bank,
              groupValue: _selectedMethod,
              onChanged: (PaymentMethod? value) {
                setState(() {
                  _selectedMethod = value!;
                });
              },
            ),

            // NEW: Conditional Bank Selection UI
            if (_selectedMethod == PaymentMethod.bank)
              Padding(
                padding: const EdgeInsets.only(
                    left: 20.0, right: 16.0, top: 10.0, bottom: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Choose Your Bank:',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                          fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      value: _selectedBank,
                      items: _bankOptions.map((bank) {
                        return DropdownMenuItem(
                          value: bank,
                          child: Text(bank),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedBank = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Details for $_selectedBank will be provided on the order confirmation screen.',
                      style:
                      const TextStyle(fontSize: 12, color: Colors.blueGrey),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 32),

            // 7. The "Pay Now" button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              // 8. Disable button when loading
              onPressed: _isLoading ? null : _processPayment,
              child: _isLoading
                  ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  : Text(
                'Pay Now ($formattedTotal)',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}