import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key, this.existingListing});

  final ShelterListing? existingListing;

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _photoUrlController = TextEditingController();

  bool _isAdopted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingListing != null) {
      final listing = widget.existingListing!;
      _typeController.text = listing.type;
      _photoUrlController.text = listing.photoUrl;
      _isAdopted = listing.isAdopted;
    }
  }

  @override
  void dispose() {
    _typeController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    final listing = ShelterListing(
      listingId: widget.existingListing?.listingId ?? '',
      shelterId: userId,
      type: _typeController.text.trim(),
      photoUrl: _photoUrlController.text.trim(),
      isAdopted: _isAdopted,
    );

    await firestore.saveShelterListing(listing);

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingListing != null
              ? 'Listing updated! 🎉'
              : 'Listing created! 🎉',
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
    final isEditing = widget.existingListing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Listing' : 'New Adoption Listing'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('💚', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Help a pet find their forever home!',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Pet Type
              PetCareTextField(
                label: 'Pet Type / Name',
                hint: 'e.g., Labrador Mix, Tabby Cat',
                controller: _typeController,
                prefixIcon: Icons.pets,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter the pet type or name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Photo URL (optional)
              PetCareTextField(
                label: 'Photo URL (optional)',
                hint: 'https://example.com/photo.jpg',
                controller: _photoUrlController,
                keyboardType: TextInputType.url,
                prefixIcon: Icons.photo_outlined,
              ),
              const SizedBox(height: 16),

              // Adoption status toggle
              Card(
                child: SwitchListTile(
                  title: Text(
                    'Already Adopted',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    _isAdopted ? 'This pet has found a home ✅' : 'Available for adoption',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  value: _isAdopted,
                  onChanged: (v) => setState(() => _isAdopted = v),
                  activeThumbColor: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              PrimaryButton(
                text: isEditing ? 'Update Listing' : 'Create Listing',
                isLoading: _isLoading,
                icon: isEditing ? Icons.check : Icons.add,
                onPressed: _saveListing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
