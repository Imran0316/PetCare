import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.service});
  final StoreService service;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late StoreService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.service;
    // Track the click
    FirestoreService().trackServiceClick(_service.serviceId);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text(_service.name),
        actions: [
          StreamBuilder<bool>(
            stream: firestore.isServiceWishlisted(userId, _service.serviceId),
            builder: (context, snapshot) {
              final isWishlisted = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_outline,
                  color: isWishlisted ? Colors.red : null,
                ),
                tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
                onPressed: () async {
                  if (isWishlisted) {
                    final items = await firestore.watchWishlistForUser(userId).first;
                    final item = items.firstWhere(
                      (i) => i.serviceId == _service.serviceId,
                      orElse: () => WishlistItem(
                        wishlistId: '',
                        userId: userId,
                        serviceId: _service.serviceId,
                        serviceName: _service.name,
                        serviceCategory: _service.category,
                        servicePrice: _service.price,
                      ),
                    );
                    if (item.wishlistId.isNotEmpty) {
                      await firestore.removeFromWishlist(item.wishlistId);
                    }
                  } else {
                    await firestore.addToWishlist(WishlistItem(
                      wishlistId: '',
                      userId: userId,
                      serviceId: _service.serviceId,
                      serviceName: _service.name,
                      serviceCategory: _service.category,
                      servicePrice: _service.price,
                      serviceDescription: _service.description,
                    ));
                  }
                },
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // Product image
          if (_service.imageUrl.isNotEmpty)
            Container(
              height: 250,
              width: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.cardDark),
              child: Image.network(
                ImageUploadService.maybeProxy(_service.imageUrl),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _PlaceholderIcon(
                  category: _service.category,
                  size: 80,
                ),
              ),
            )
          else
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.cardDark),
              child: _PlaceholderIcon(
                category: _service.category,
                size: 80,
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _service.category,
                    style: AppTheme.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Name and price
                Text(
                  _service.name,
                  style: AppTheme.sora(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${_service.price.toStringAsFixed(2)}',
                  style: AppTheme.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryLight,
                  ),
                ),
                const SizedBox(height: 16),

                // Stats
                Row(
                  children: [
                    _StatBadge(
                      icon: Icons.visibility_outlined,
                      label: '${_service.clickCount} views',
                    ),
                    const SizedBox(width: 12),
                    _StatBadge(
                      icon: Icons.category_outlined,
                      label: _service.category,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Description
                if (_service.description.isNotEmpty) ...[
                  Text(
                    'Description',
                    style: AppTheme.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _service.description,
                    style: AppTheme.sora(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Action buttons
                if (_service.externalUrl.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(_service.externalUrl);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Visit Store'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // The store screen handles the booking dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Return to the store and tap "Book Service" for ${_service.name}',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Book This Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDark,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: AppTheme.primaryLight.withValues(alpha: 0.15),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryLight),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTheme.sora(fontSize: 12, color: Colors.white70),
        ),
      ],
    ),
  );
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.category, this.size = 40});
  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (category.toLowerCase()) {
      case 'grooming':
        icon = Icons.content_cut;
        break;
      case 'food':
        icon = Icons.restaurant;
        break;
      case 'toys':
        icon = Icons.sports_esports;
        break;
      case 'health':
        icon = Icons.health_and_safety;
        break;
      default:
        icon = Icons.store;
    }
    return Center(
      child: Icon(
        icon,
        size: size,
        color: AppTheme.primaryDark.withValues(alpha: 0.4),
      ),
    );
  }
}
