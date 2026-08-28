import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';

class ProductPurchaseScreen extends StatefulWidget {
  const ProductPurchaseScreen({super.key, required this.product});
  final Product product;

  @override
  State<ProductPurchaseScreen> createState() => _ProductPurchaseScreenState();
}

class _ProductPurchaseScreenState extends State<ProductPurchaseScreen> {
  int _quantity = 1;
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _total => widget.product.price * _quantity;

  Future<void> _purchase() async {
    if (widget.product.stock < _quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough stock available.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final auth = context.read<AuthService>();
    final userId = auth.currentUser?.uid ?? '';
    final userRole = (await auth.getUserRole())?.name ?? 'petOwner';
    final userProfile = await auth.getUserProfile();
    final buyerName = userProfile?['name'] as String? ?? 'Buyer';
    final firestore = FirestoreService();

    try {
      await firestore.trackProductClick(widget.product.productId);
      await firestore.saveProductPurchase(
        ProductPurchase(
          purchaseId: '',
          productId: widget.product.productId,
          productName: widget.product.name,
          productCategory: widget.product.category,
          productPrice: widget.product.price,
          storeOwnerId: widget.product.storeOwnerId,
          buyerId: userId,
          buyerRole: userRole,
          quantity: _quantity,
          buyerName: buyerName,
          notes: _notesController.text.trim(),
        ),
      );

      await firestore.addNotification(
        userId: userId,
        title: 'Order placed',
        body:
            'Your order for ${_quantity}x ${widget.product.name} has been submitted.',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Order Placed! 🎉'),
          content: Text(
            'Your order for ${_quantity}x ${widget.product.name} has been sent to the store owner. '
            'Total: \$${_total.toStringAsFixed(2)}',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDark,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        children: [
          // Product image
          if (product.imageUrl.isNotEmpty)
            Container(
              height: 250,
              width: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.cardDark),
              child: Image.network(
                ImageUploadService.maybeProxy(product.imageUrl),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.shopping_bag,
                    size: 80,
                    color: AppTheme.primaryDark.withValues(alpha: 0.3),
                  ),
                ),
              ),
            )
          else
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(color: AppTheme.cardDark),
              child: Center(
                child: Icon(
                  Icons.shopping_bag,
                  size: 80,
                  color: AppTheme.primaryDark.withValues(alpha: 0.3),
                ),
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
                    product.category,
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
                  product.name,
                  style: AppTheme.sora(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: AppTheme.sora(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryLight,
                  ),
                ),
                const SizedBox(height: 8),

                // Stock info
                Row(
                  children: [
                    Icon(
                      product.stock > 0 ? Icons.check_circle : Icons.cancel,
                      size: 16,
                      color: product.stock > 0
                          ? AppTheme.primaryLight
                          : Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      product.stock > 0
                          ? '${product.stock} in stock'
                          : 'Out of stock',
                      style: AppTheme.sora(
                        fontSize: 13,
                        color: product.stock > 0
                            ? Colors.white70
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Description
                if (product.description.isNotEmpty) ...[
                  Text(
                    'Description',
                    style: AppTheme.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: AppTheme.sora(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Quantity selector
                Text(
                  'Quantity',
                  style: AppTheme.sora(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppTheme.primaryLight.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        icon: const Icon(Icons.remove),
                        color: AppTheme.primaryLight,
                      ),
                      Expanded(
                        child: Text(
                          '$_quantity',
                          textAlign: TextAlign.center,
                          style: AppTheme.sora(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _quantity < product.stock
                            ? () => setState(() => _quantity++)
                            : null,
                        icon: const Icon(Icons.add),
                        color: AppTheme.primaryLight,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Notes
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Special requests (optional)',
                    labelText: 'Notes',
                  ),
                ),
                const SizedBox(height: 24),

                // Total and purchase button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppTheme.primaryLight.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total',
                            style: AppTheme.sora(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '\$${_total.toStringAsFixed(2)}',
                            style: AppTheme.sora(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              _isLoading || product.stock < _quantity
                                  ? null
                                  : _purchase,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryDark,
                            foregroundColor: AppTheme.white,
                            disabledBackgroundColor:
                                AppTheme.primaryDark.withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: AppTheme.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'Purchase',
                                  style: AppTheme.sora(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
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
