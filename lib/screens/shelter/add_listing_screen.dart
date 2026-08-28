import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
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
  final _ageController = TextEditingController();
  final _healthStatusController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedGender = '';
  bool _isAdopted = false;
  bool _isLoading = false;
  XFile? _selectedImage;

  static const _imgBbApiKey = String.fromEnvironment(
    'IMGBB_API_KEY',
    defaultValue: '996b1da4d5d013edcdecffdabbe50744',
  );

  @override
  void initState() {
    super.initState();
    if (widget.existingListing != null) {
      final listing = widget.existingListing!;
      _typeController.text = listing.type;
      _photoUrlController.text = listing.photoUrl;
      _ageController.text = listing.age > 0 ? listing.age.toString() : '';
      _selectedGender = listing.gender;
      _healthStatusController.text = listing.healthStatus;
      _descriptionController.text = listing.description;
      _isAdopted = listing.isAdopted;
    }
  }

  @override
  void dispose() {
    _typeController.dispose();
    _photoUrlController.dispose();
    _ageController.dispose();
    _healthStatusController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) setState(() => _selectedImage = image);
  }

  Future<String> _uploadImage() async {
    if (_selectedImage == null) return _photoUrlController.text.trim();
    final bytes = await _selectedImage!.readAsBytes();
    final response = await http.post(
      Uri.parse('https://api.imgbb.com/1/upload'),
      body: {'key': _imgBbApiKey, 'image': base64Encode(bytes)},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Photo upload failed (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url = (data['data'] as Map<String, dynamic>?)?['display_url'] as String?;
    if (url == null || url.isEmpty) throw Exception('Photo URL was missing.');
    return url;
  }

  Future<void> _saveListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    String photoUrl;
    try {
      photoUrl = await _uploadImage();
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
        );
      }
      return;
    }

    final listing = ShelterListing(
      listingId: widget.existingListing?.listingId ?? '',
      shelterId: userId,
      type: _typeController.text.trim(),
      photoUrl: photoUrl,
      isAdopted: _isAdopted,
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      gender: _selectedGender,
      healthStatus: _healthStatusController.text.trim(),
      description: _descriptionController.text.trim(),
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

              // Photo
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
                  backgroundColor: AppTheme.darkGreenBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              if (_selectedImage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _selectedImage!.name,
                  style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textLight),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),

              // Age
              PetCareTextField(
                label: 'Age (years)',
                hint: 'e.g., 2',
                controller: _ageController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.cake_outlined,
              ),
              const SizedBox(height: 16),

              // Gender
              Text(
                'Gender',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                children: ['Male', 'Female', 'Unknown'].map((gender) {
                  final isSelected = _selectedGender == gender;
                  return ChoiceChip(
                    label: Text(gender),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedGender = gender),
                    selectedColor: AppTheme.primaryDark,
                    labelStyle: GoogleFonts.poppins(
                      color: isSelected ? Colors.white : AppTheme.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Health Status
              PetCareTextField(
                label: 'Health Status',
                hint: 'e.g., Healthy, Vaccinated, Needs care',
                controller: _healthStatusController,
                prefixIcon: Icons.health_and_safety_outlined,
              ),
              const SizedBox(height: 16),

              // Description
              PetCareTextField(
                label: 'Description',
                hint: 'Tell potential adopters about this pet...',
                controller: _descriptionController,
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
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
