import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';
import 'product_purchase_screen.dart';

class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen({super.key});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  final _search = TextEditingController();
  String _category = 'All';
  String _sortBy = 'name';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Product> _sortProducts(List<Product> products) {
    final sorted = List<Product>.from(products);
    switch (_sortBy) {
      case 'price_low':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'popularity':
        sorted.sort((a, b) => b.clickCount.compareTo(a.clickCount));
        break;
      case 'name':
      default:
        sorted.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'My orders',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: FirestoreService().watchAllProducts(),
        builder: (context, snapshot) {
          var products = (snapshot.data ?? []).where((p) {
            return p.isAvailable &&
                (_category == 'All' || p.category == _category) &&
                (query.isEmpty ||
                    p.name.toLowerCase().contains(query) ||
                    p.description.toLowerCase().contains(query));
          }).toList();
          products = _sortProducts(products);

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: AppTheme.sora(fontSize: 15, color: AppTheme.white),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryLight),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.primaryLight),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ),
              // Category chips
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: ['All', 'Food', 'Grooming', 'Toys', 'Health', 'Accessories', 'Other'].map((cat) {
                    final isSelected = _category == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _category = cat),
                        selectedColor: AppTheme.primaryLight,
                        checkmarkColor: AppTheme.primaryDark,
                        backgroundColor: AppTheme.darkGreenBg,
                        labelStyle: AppTheme.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight.withValues(alpha: 0.7),
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight.withValues(alpha: 0.2),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              // Sort row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      '${products.length} products',
                      style: AppTheme.sora(fontSize: 13, color: Colors.white70),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      onSelected: (value) => setState(() => _sortBy = value),
                      icon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sort, size: 18, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            _sortLabel,
                            style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'name', child: Text('Sort by Name')),
                        const PopupMenuItem(value: 'price_low', child: Text('Price: Low → High')),
                        const PopupMenuItem(value: 'price_high', child: Text('Price: High → Low')),
                        const PopupMenuItem(value: 'popularity', child: Text('Most Popular')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Products grid/list
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              size: 56,
                              color: Colors.white38,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No products found',
                              style: AppTheme.sora(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pet supplies will appear here once listed.',
                              style: AppTheme.sora(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) => _ProductGridCard(
                          product: products[index],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  String get _sortLabel {
    switch (_sortBy) {
      case 'price_low':
        return 'Price ↑';
      case 'price_high':
        return 'Price ↓';
      case 'popularity':
        return 'Popular';
      default:
        return 'Name';
    }
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductPurchaseScreen(product: product),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Container(
              height: 110,
              width: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.cardDark),
              child: product.imageUrl.isNotEmpty
                  ? Image.network(
                      ImageUploadService.maybeProxy(product.imageUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _PlaceholderIcon(
                        category: product.category,
                      ),
                    )
                  : _PlaceholderIcon(category: product.category),
            ),
            // Product info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: AppTheme.sora(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.category,
                      style: AppTheme.sora(
                        fontSize: 10,
                        color: AppTheme.primaryLight,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: AppTheme.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                        ),
                        if (product.stock > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryLight.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'In stock',
                              style: AppTheme.sora(
                                fontSize: 9,
                                color: AppTheme.primaryLight,
                              ),
                            ),
                          )
                        else
                          Text(
                            'Out of stock',
                            style: AppTheme.sora(
                              fontSize: 9,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (category.toLowerCase()) {
      case 'food':
        icon = Icons.restaurant;
        break;
      case 'grooming':
        icon = Icons.content_cut;
        break;
      case 'toys':
        icon = Icons.sports_esports;
        break;
      case 'health':
        icon = Icons.health_and_safety;
        break;
      case 'accessories':
        icon = Icons.watch;
        break;
      default:
        icon = Icons.shopping_bag;
    }
    return Center(
      child: Icon(
        icon,
        size: 36,
        color: AppTheme.primaryDark.withValues(alpha: 0.4),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// My Orders Screen
// ═══════════════════════════════════════════════════════════════════
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<List<ProductPurchase>>(
        stream: firestore.watchPurchasesForBuyer(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      size: 56,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No orders yet',
                    style: AppTheme.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your product orders will appear here.',
                    style: AppTheme.sora(fontSize: 14, color: AppTheme.textLight),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = orders[index];
              final statusColor = order.status == 'confirmed'
                  ? AppTheme.primaryLight
                  : order.status == 'cancelled'
                      ? Colors.red
                      : Colors.orange;
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withValues(alpha: 0.15),
                    child: Icon(
                      order.status == 'confirmed'
                          ? Icons.check_circle
                          : order.status == 'cancelled'
                              ? Icons.cancel
                              : Icons.hourglass_top,
                      color: statusColor,
                    ),
                  ),
                  title: Text(
                    order.productName,
                    style: AppTheme.sora(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${order.quantity}x · \$${(order.productPrice * order.quantity).toStringAsFixed(2)}\nStatus: ${order.status}',
                    style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
