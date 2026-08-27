import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import 'wishlist_screen.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _search = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_outline),
            tooltip: 'Wishlist',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const WishlistScreen())),
          ),
        ],
      ),
      body: StreamBuilder<List<StoreService>>(
        stream: FirestoreService().watchAllStoreServices(),
        builder: (context, snapshot) {
          final services = (snapshot.data ?? []).where((service) {
            return (_category == 'All' || service.category == _category) &&
                (query.isEmpty || service.name.toLowerCase().contains(query));
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Search products',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['All', 'Food', 'Grooming', 'Toys', 'Health']
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _category = value ?? 'All'),
              ),
              const SizedBox(height: 12),
              if (services.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: Text('No products found yet.')),
                )
              else
                ...services.map(
                  (service) => _StoreServiceCard(service: service),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StoreServiceCard extends StatelessWidget {
  const _StoreServiceCard({required this.service});
  final StoreService service;

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'grooming':
        return Icons.content_cut;
      case 'boarding':
        return Icons.hotel;
      case 'supplies':
        return Icons.shopping_bag;
      case 'training':
        return Icons.school;
      case 'veterinary':
        return Icons.local_hospital;
      case 'food':
        return Icons.restaurant;
      case 'toys':
        return Icons.sports_esports;
      case 'health':
        return Icons.health_and_safety;
      default:
        return Icons.store;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryDark.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconForCategory(service.category),
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: AppTheme.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.category,
                    style: AppTheme.sora(
                      fontSize: 12,
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: AppTheme.sora(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  '\$${service.price.toStringAsFixed(2)}',
                  style: AppTheme.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                // Wishlist heart button
                StreamBuilder<bool>(
                  stream: firestore.isServiceWishlisted(
                    userId,
                    service.serviceId,
                  ),
                  builder: (context, snapshot) {
                    final isWishlisted = snapshot.data ?? false;
                    return IconButton(
                      icon: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_outline,
                        color: isWishlisted ? Colors.red : AppTheme.textLight,
                        size: 22,
                      ),
                      tooltip: isWishlisted
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      onPressed: () async {
                        if (isWishlisted) {
                          // Find and remove
                          final items = await firestore
                              .watchWishlistForUser(userId)
                              .first;
                          final item = items.firstWhere(
                            (i) => i.serviceId == service.serviceId,
                            orElse: () => WishlistItem(
                              wishlistId: '',
                              userId: userId,
                              serviceId: service.serviceId,
                              serviceName: service.name,
                              serviceCategory: service.category,
                              servicePrice: service.price,
                            ),
                          );
                          if (item.wishlistId.isNotEmpty) {
                            await firestore.removeFromWishlist(item.wishlistId);
                          }
                        } else {
                          await firestore.addToWishlist(
                            WishlistItem(
                              wishlistId: '',
                              userId: userId,
                              serviceId: service.serviceId,
                              serviceName: service.name,
                              serviceCategory: service.category,
                              servicePrice: service.price,
                              serviceDescription: service.description,
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
