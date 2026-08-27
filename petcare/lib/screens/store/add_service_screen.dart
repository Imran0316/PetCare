import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key, this.existingService});

  final StoreService? existingService;

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _externalUrlController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedCategory = 'Grooming';
  bool _isLoading = false;

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Grooming', 'icon': '✂️'},
    {'name': 'Boarding', 'icon': '🏨'},
    {'name': 'Supplies', 'icon': '🛍️'},
    {'name': 'Training', 'icon': '🎓'},
    {'name': 'Veterinary', 'icon': '💊'},
    {'name': 'Other', 'icon': '⭐'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingService != null) {
      final s = widget.existingService!;
      _nameController.text = s.name;
      _descriptionController.text = s.description;
      _priceController.text = s.price.toString();
      _externalUrlController.text = s.externalUrl;
      _imageUrlController.text = s.imageUrl;
      _selectedCategory = s.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _externalUrlController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveService() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    final service = StoreService(
      serviceId: widget.existingService?.serviceId ?? '',
      storeOwnerId: userId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0.0,
      category: _selectedCategory,
      externalUrl: _externalUrlController.text.trim(),
      clickCount: widget.existingService?.clickCount ?? 0,
      imageUrl: _imageUrlController.text.trim(),
    );

    await firestore.saveStoreService(service);

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingService != null
              ? 'Service updated! 🎉'
              : 'Service added! 🎉',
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
    final isEditing = widget.existingService != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Service' : 'Add Service'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category selector
              Text(
                'Service Category',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat['name'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategory = cat['name'] as String),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryDark
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cat['icon'] as String,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat['name'] as String,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? AppTheme.white
                                  : Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Service Name
              PetCareTextField(
                label: 'Service Name',
                hint: 'e.g., Premium Dog Grooming',
                controller: _nameController,
                prefixIcon: Icons.label_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a service name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              PetCareTextField(
                label: 'Description',
                hint: 'Describe what this service includes...',
                controller: _descriptionController,
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Image URL
              PetCareTextField(
                label: 'Image URL (optional)',
                hint: 'https://example.com/product.jpg',
                controller: _imageUrlController,
                keyboardType: TextInputType.url,
                prefixIcon: Icons.photo_outlined,
              ),
              const SizedBox(height: 16),

              // Price
              PetCareTextField(
                label: 'Price (\$)',
                hint: '0.00',
                controller: _priceController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.attach_money,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter the price';
                  }
                  if (double.tryParse(v.trim()) == null) {
                    return 'Please enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // External URL
              PetCareTextField(
                label: 'Purchase URL (optional)',
                hint: 'https://example.com/buy',
                controller: _externalUrlController,
                keyboardType: TextInputType.url,
                prefixIcon: Icons.link,
              ),
              const SizedBox(height: 32),

              // Save button
              PrimaryButton(
                text: isEditing ? 'Update Service' : 'Add Service',
                isLoading: _isLoading,
                icon: isEditing ? Icons.check : Icons.add,
                onPressed: _saveService,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
