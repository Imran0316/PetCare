import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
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
  final _photoUrlController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _petNameController.dispose();
    _adopterNameController.dispose();
    _storyController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveStory() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    await firestore.saveSuccessStory(
      SuccessStory(
        storyId: '',
        shelterId: userId,
        petName: _petNameController.text.trim(),
        adopterName: _adopterNameController.text.trim(),
        story: _storyController.text.trim(),
        photoUrl: _photoUrlController.text.trim(),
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
                  color: AppTheme.primaryDark.withValues(alpha: 0.08),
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
                          color: AppTheme.primaryDark,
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
              PetCareTextField(
                label: 'Photo URL (optional)',
                hint: 'https://example.com/photo.jpg',
                controller: _photoUrlController,
                prefixIcon: Icons.photo_outlined,
              ),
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
