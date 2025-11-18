import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';


import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';

// Your custom color scheme
const Color kRichBlack = Color(0xFF222831);
const Color kPrimary = Color(0xFF00ADB5);
const Color kSecondary = Color(0xFF393E46);

enum MenuItem {
  orders,
  admin,
  profile,
  // signOut, // Removed Sign Out option
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  // *** CATEGORY FILTER STATE ***
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Shampoo',
    'Conditioner',
    'Hair Tools',
    'Styling',
  ];
  // **********************************

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'];
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  void _performSearch(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  void _selectCategory(String category) {
    // We are now using the exact category label for the query.

    // --- START CATEGORY FILTER DIAGNOSTIC ---
    // Diagnostic printout shows the exact value being used in the query.
    print('--- CATEGORY FILTER DIAGNOSTIC ---');
    print('Selected Chip Label: $category');
    print('Database Query Field: category');
    print('Firestore Query Value: "$category" (Must match database exactly)');
    // --- END CATEGORY FILTER DIAGNOSTIC ---

    setState(() {
      _selectedCategory = category;
      _searchController.clear();
      _searchQuery = '';
      _isSearching = false;
    });
  }

  // Helper method for handling menu item selection
  void _onMenuItemSelected(MenuItem item) {
    switch (item) {
      case MenuItem.orders:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
        );
        break;
      case MenuItem.admin:
        if (_userRole == 'admin') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
          );
        }
        break;
      case MenuItem.profile:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        break;
    // Removed MenuItem.signOut case
    }
  }

  // Builds the overflow menu for less critical actions
  Widget _buildMenuAction(BuildContext context) {
    return PopupMenuButton<MenuItem>(
      onSelected: _onMenuItemSelected,
      icon: const Icon(Icons.more_vert),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: MenuItem.profile,
          child: Text('Profile'),
        ),
        const PopupMenuItem(
          value: MenuItem.orders,
          child: Text('My Orders'),
        ),
        if (_userRole == 'admin')
          const PopupMenuItem(
            value: MenuItem.admin,
            child: Text('Admin Panel'),
          ),
        // Removed Sign Out item from the menu
        // const PopupMenuItem(
        //   value: MenuItem.signOut,
        //   child: Text('Sign Out'),
        // ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? Container(
          height: 40, // Fixed height for consistent alignment
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _performSearch,
            autofocus: true,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              hintText: 'Search products...',
              hintStyle: TextStyle(color: Colors.black54),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              isDense: true,
            ),
            cursorColor: kPrimary,
          ),
        )
            : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/app_logo.png',
              height: 40,
            ),
            const SizedBox(width: 8),
            const Text(
              'Aurah Shop', // Re-added title for clarity
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: kRichBlack,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Search Icon Button - Toggles between search and close
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            tooltip: 'Search',
            onPressed: _toggleSearch,
          ),

          // Only show other actions when not searching
          if (!_isSearching) ...[
            // Cart (Essential Action)
            Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text(cart.itemCount.toString()),
                  isLabelVisible: cart.itemCount > 0,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),

            // Notifications (Essential Action)
            const NotificationIcon(),

            // Overflow Menu (Contains Profile, Orders, Admin)
            _buildMenuAction(context),
          ],
        ],
      ),

      // Use a Column to stack category filters and the product grid
      body: Column(
        children: [
          // *** CATEGORY FILTER CHIPS ***
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      selectedColor: kPrimary.withOpacity(0.8),
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: _selectedCategory == category ? Colors.white : kRichBlack,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: Colors.grey[200],
                      onSelected: (selected) {
                        _selectCategory(category);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const Divider(height: 1, thickness: 1),

          // *** PRODUCT STREAMBUILDER ***
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _selectedCategory == 'All' || _selectedCategory.isEmpty
                  ? FirebaseFirestore.instance
                  .collection('products')
                  .orderBy('createdAt', descending: true)
                  .snapshots()
                  : FirebaseFirestore.instance
                  .collection('products')
              // *** UPDATED HERE: Using _selectedCategory directly ***
                  .where('category', isEqualTo: _selectedCategory)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      _selectedCategory == 'All'
                          ? 'No products found. Add some in the Admin Panel!'
                          : 'No products found in the "$_selectedCategory" category.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kSecondary),
                    ),
                  );
                }

                final products = snapshot.data!.docs;

                // Filter products based on search query
                final filteredProducts = _searchQuery.isEmpty
                    ? products
                    : products.where((product) {
                  final productData = product.data() as Map<String, dynamic>;
                  final productName = productData['name']?.toString().toLowerCase() ?? '';
                  final productDescription = productData['description']?.toString().toLowerCase() ?? '';
                  // IMPORTANT: If you want search to work across categories, ensure productData['category'] is consistent (either always original label or always lowercase).
                  final productCategory = productData['category']?.toString().toLowerCase() ?? '';
                  return productName.contains(_searchQuery) ||
                      productDescription.contains(_searchQuery) ||
                      productCategory.contains(_searchQuery);
                }).toList();

                if (filteredProducts.isEmpty && _searchQuery.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: kSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No products found for "$_searchQuery" in $_selectedCategory.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: kSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(10.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 3 / 4,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final productDoc = filteredProducts[index];
                    final productData = productDoc.data() as Map<String, dynamic>;

                    final String category = productData['category'] ?? 'Uncategorized';

                    // Fixed: Safely convert price from num (int/double) to double
                    final double price = (productData['price'] as num?)?.toDouble() ?? 0.0;

                    return ProductCard(
                      productName: productData['name'],
                      price: price,
                      imageUrl: productData['imageUrl'],
                      category: category,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              productData: productData,
                              productId: productDoc.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // MODIFICATION: Removed mini: true for better FAB/Badge alignment
      floatingActionButton: _userRole == 'user'
          ? StreamBuilder<DocumentSnapshot>(
        stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
        builder: (context, snapshot) {
          int unreadCount = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data();
            if (data != null) {
              unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
            }
          }

          return Badge(
            label: Text('$unreadCount'),
            isLabelVisible: unreadCount > 0,
            child: FloatingActionButton(
              // The mini: true property was removed here.
              tooltip: 'Customer Support Chat', // Added for accessibility
              backgroundColor: kPrimary,
              child: const Icon(Icons.support_agent, color: Colors.white),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      chatRoomId: _currentUser!.uid,
                    ),
                  ),
                );
              },
            ),
          );
        },
      )
          : null,
    );
  }
}