import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class ManageProductsScreen extends StatelessWidget {
  const ManageProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add product',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddProductScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: firestore.watchProductsForStore(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'No products yet',
              subtitle: 'Add pet supplies, toys, food, or health products',
              actionText: 'Add Product',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddProductScreen()),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final product = products[index];
              return _ProductManageCard(product: product);
            },
          );
        },
      ),
    );
  }
}

class _ProductManageCard extends StatelessWidget {
  const _ProductManageCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Product image
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryLight.withValues(alpha: 0.15),
                ),
              ),
              child: product.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        ImageUploadService.maybeProxy(product.imageUrl),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _CategoryIcon(category: product.category),
                      ),
                    )
                  : _CategoryIcon(category: product.category),
            ),
            const SizedBox(width: 14),
            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTheme.sora(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.category,
                    style: AppTheme.sora(
                      fontSize: 12,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: AppTheme.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Stock: ${product.stock}',
                        style: AppTheme.sora(
                          fontSize: 12,
                          color: product.stock > 0
                              ? Colors.white70
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddProductScreen(existing: product),
                    ),
                  );
                } else if (action == 'toggle') {
                  await firestore.saveProduct(
                    Product(
                      productId: product.productId,
                      storeOwnerId: product.storeOwnerId,
                      name: product.name,
                      description: product.description,
                      price: product.price,
                      category: product.category,
                      imageUrl: product.imageUrl,
                      stock: product.stock,
                      isAvailable: !product.isAvailable,
                      clickCount: product.clickCount,
                      createdAt: product.createdAt,
                    ),
                  );
                } else if (action == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete product?'),
                      content: Text(
                        'This will permanently remove "${product.name}".',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await firestore.deleteProduct(product.productId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Product deleted.')),
                      );
                    }
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                    product.isAvailable ? 'Mark unavailable' : 'Mark available',
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category});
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
      default:
        icon = Icons.shopping_bag;
    }
    return Center(
      child: Icon(
        icon,
        size: 28,
        color: AppTheme.primaryLight.withValues(alpha: 0.5),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Add / Edit Product Screen
// ═══════════════════════════════════════════════════════════════════
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, this.existing});
  final Product? existing;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  String _category = 'Food';
  bool _isAvailable = true;
  bool _isLoading = false;
  XFile? _selectedImage;
  final _uploadService = ImageUploadService();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final p = widget.existing!;
      _nameController.text = p.name;
      _descriptionController.text = p.description;
      _priceController.text = p.price.toString();
      _stockController.text = p.stock.toString();
      _category = p.category;
      _isAvailable = p.isAvailable;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) setState(() => _selectedImage = image);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    String imageUrl = widget.existing?.imageUrl ?? '';
    try {
      if (_selectedImage != null) {
        imageUrl = await _uploadService.uploadImage(_selectedImage!);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
      return;
    }

    await firestore.saveProduct(
      Product(
        productId: widget.existing?.productId ?? '',
        storeOwnerId: userId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.tryParse(_priceController.text.trim()) ?? 0.0,
        category: _category,
        imageUrl: imageUrl,
        stock: int.tryParse(_stockController.text.trim()) ?? 0,
        isAvailable: _isAvailable,
        clickCount: widget.existing?.clickCount ?? 0,
        createdAt: widget.existing?.createdAt,
      ),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existing != null ? 'Product updated! ✅' : 'Product added! 🎉',
        ),
        backgroundColor: AppTheme.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Category hint
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'List your pet supplies for owners and shelters to purchase.',
                      style: AppTheme.sora(
                        fontSize: 13,
                        color: AppTheme.primaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PetCareTextField(
              label: 'Product Name',
              hint: 'e.g., Premium Dog Food, Cat Toy Set',
              controller: _nameController,
              prefixIcon: Icons.shopping_bag_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter product name' : null,
            ),
            const SizedBox(height: 16),
            // Category selector
            Text(
              'Category',
              style: AppTheme.sora(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Food', 'Grooming', 'Toys', 'Health', 'Accessories', 'Other']
                  .map((cat) {
                final isSelected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _category = cat),
                  selectedColor: AppTheme.primaryDark,
                  labelStyle: AppTheme.sora(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Description',
              hint: 'Describe the product...',
              controller: _descriptionController,
              prefixIcon: Icons.description_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Photo upload
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _pickImage,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(
                _selectedImage == null ? 'Upload Photo' : 'Photo Selected',
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: BorderSide(
                  color: _selectedImage == null
                      ? AppTheme.primaryLight
                      : AppTheme.primaryLight.withValues(alpha: 0.45),
                ),
                foregroundColor: AppTheme.primaryLight,
                backgroundColor: const Color(0xFF1A4028),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            if (_selectedImage != null) ...[
              const SizedBox(height: 8),
              Text(
                _selectedImage!.name,
                style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PetCareTextField(
                    label: 'Price (\$)',
                    hint: '0.00',
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.attach_money,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Enter price';
                      if (double.tryParse(v.trim()) == null) return 'Invalid price';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PetCareTextField(
                    label: 'Stock',
                    hint: '0',
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.inventory_outlined,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Enter stock';
                      if (int.tryParse(v.trim()) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(
                'Available for purchase',
                style: AppTheme.sora(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                _isAvailable ? 'Visible in store' : 'Hidden from store',
                style: AppTheme.sora(fontSize: 12, color: Colors.white70),
              ),
              value: _isAvailable,
              onChanged: (v) => setState(() => _isAvailable = v),
              activeThumbColor: AppTheme.primaryDark,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              text: isEditing ? 'Update Product' : 'Add Product',
              isLoading: _isLoading,
              icon: isEditing ? Icons.check : Icons.add,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
