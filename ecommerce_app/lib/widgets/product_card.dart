import 'package:flutter/material.dart';

// Define the custom colors used in the HomeScreen code snippet for consistency
const Color kSecondary = Color(0xFF393E46);
const Color kRichBlack = Color(0xFF222831);

class ProductCard extends StatelessWidget {
  final String productName;
  // *** FIXED: Changed type from double to num for flexibility ***
  final num price;
  final String imageUrl;
  final VoidCallback onTap;
  final bool hasDiscount;
  final int discountPercentage;

  final String category;

  const ProductCard({
    super.key,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap,
    this.hasDiscount = false,
    this.discountPercentage = 0,
    required this.category,
  });

  // Calculate discounted price automatically
  double get discountedPrice {
    // Convert price to double before calculation to ensure result type is double
    double originalPrice = price.toDouble();

    if (hasDiscount && discountPercentage > 0) {
      return originalPrice - (originalPrice * discountPercentage / 100);
    }
    return originalPrice;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160, // Fixed width for consistent grid
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image section with discount badge
                Stack(
                  children: [
                    SizedBox( // Changed Container to SizedBox for simplicity
                      height: 120, // Fixed height for images
                      width: double.infinity,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[100],
                            child: Center(
                              child: CircularProgressIndicator(
                                color: kSecondary,
                                strokeWidth: 2,
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          // This is what displays when the URL is bad or inaccessible
                          return Container(
                            color: Colors.grey[100],
                            child: const Center(
                              child: Icon(Icons.photo, size: 32, color: Colors.grey),
                            ),
                          );
                        },
                      ),
                    ),

                    // Discount badge
                    if (hasDiscount && discountPercentage > 0)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '$discountPercentage% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // Content section
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // DISPLAY THE CATEGORY HERE
                      Text(
                        category.toUpperCase(), // Display category name
                        style: TextStyle(
                          fontSize: 10,
                          color: kSecondary, // Use your secondary color or a lighter gray
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      // Product name
                      Text(
                        productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          height: 1.3,
                          color: kRichBlack,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      // Price section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasDiscount && discountPercentage > 0)
                            Text(
                              '₱${price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                                decoration: TextDecoration.lineThrough,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          Text(
                            '₱${discountedPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: hasDiscount ? const Color(0xFF00C853) : kRichBlack,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}