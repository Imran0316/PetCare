import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class AddSuccessStoryScreen extends StatefulWidget {
  const AddSuccessStoryScreen({super.key});

  @override
  State<AddSuccessStoryScreen> createState() => _AddSuccessStoryScreenState();
}

class _AddSuccessStoryScreenState extends State<AddSuccessStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _petNameController = TextEditingController();
  final _adopterNameController = TextEditingController();
  final _storyController = TextEditingController();

  bool _isLoading = false;
  XFile? _selectedImage;
  final _uploadService = ImageUploadService();

  @override
  void dispose() {
    _petNameController.dispose();
    _adopterNameController.dispose();
    _storyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) setState(() => _selectedImage = image);
  }

  Future<String> _uploadImage() async {
    if (_selectedImage == null) return '';
    return _uploadService.uploadImage(_selectedImage!);
  }

  Future<void> _saveStory() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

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

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    await firestore.saveSuccessStory(
      SuccessStory(
        storyId: '',
        shelterId: userId,
        petName: _petNameController.text.trim(),
        adopterName: _adopterNameController.text.trim(),
        story: _storyController.text.trim(),
        photoUrl: photoUrl,
      ),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Success story shared! 🎉'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share a Success Story')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('🏠', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Share a happy adoption story and inspire others!',
                        style: AppTheme.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.primaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PetCareTextField(
                label: 'Pet Name',
                hint: 'e.g., Buddy',
                controller: _petNameController,
                prefixIcon: Icons.pets,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter pet name' : null,
              ),
              const SizedBox(height: 16),
              PetCareTextField(
                label: 'Adopter Name',
                hint: 'e.g., The Johnson Family',
                controller: _adopterNameController,
                prefixIcon: Icons.person_outline,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter adopter name' : null,
              ),
              const SizedBox(height: 16),
              PetCareTextField(
                label: 'Your Story',
                hint: 'Tell us about this happy adoption...',
                controller: _storyController,
                prefixIcon: Icons.article_outlined,
                maxLines: 5,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Write the story' : null,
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
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Share Story',
                icon: Icons.share,
                isLoading: _isLoading,
                onPressed: _saveStory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
