import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key, this.existingPet});

  final Pet? existingPet;

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _selectedSpecies = 'Dog';
  String? _selectedGender;
  XFile? _selectedImage;
  String _photoUrl = '';
  bool _isLoading = false;

  // ImgBB is retained for the free Firebase plan and local web development.
  static const _imgBbApiKey = String.fromEnvironment(
    'IMGBB_API_KEY',
    defaultValue: '996b1da4d5d013edcdecffdabbe50744',
  );

  static const List<Map<String, String>> _speciesOptions = [
    {'name': 'Dog', 'emoji': '🐶'},
    {'name': 'Cat', 'emoji': '🐱'},
    {'name': 'Bird', 'emoji': '🐦'},
    {'name': 'Fish', 'emoji': '🐠'},
    {'name': 'Rabbit', 'emoji': '🐰'},
    {'name': 'Hamster', 'emoji': '🐹'},
    {'name': 'Turtle', 'emoji': '🐢'},
    {'name': 'Snake', 'emoji': '🐍'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingPet != null) {
      final pet = widget.existingPet!;
      _nameController.text = pet.name;
      _breedController.text = pet.breed;
      _ageController.text = pet.age.toString();
      _weightController.text = pet.weightKg?.toString() ?? '';
      _heightController.text = pet.heightCm?.toString() ?? '';
      _photoUrl = pet.photoUrl;
      _selectedSpecies = pet.species;
      _selectedGender = pet.gender.isEmpty ? null : pet.gender;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && mounted) setState(() => _selectedImage = image);
  }

  Future<String> _uploadImage() async {
    if (_selectedImage == null) return _photoUrl;
    final bytes = await _selectedImage!.readAsBytes();
    final response = await http.post(
      Uri.parse('https://api.imgbb.com/1/upload'),
      body: {'key': _imgBbApiKey, 'image': base64Encode(bytes)},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Photo upload failed (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url =
        (data['data'] as Map<String, dynamic>?)?['display_url'] as String?;
    if (url == null || url.isEmpty) throw Exception('Photo URL was missing.');
    return url;
  }

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGender == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a gender.')));
      return;
    }

    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    try {
      final photoUrl = await _uploadImage();
      final pet = Pet(
        petId: widget.existingPet?.petId ?? '',
        ownerId: userId,
        name: _nameController.text.trim(),
        species: _selectedSpecies,
        breed: _breedController.text.trim(),
        age: int.tryParse(_ageController.text.trim()) ?? 0,
        gender: _selectedGender!,
        photoUrl: photoUrl,
        weightKg: double.tryParse(_weightController.text.trim()),
        heightCm: double.tryParse(_heightController.text.trim()),
      );
      await firestore.savePet(pet);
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

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingPet != null ? 'Pet updated! 🎉' : 'Pet added! 🎉',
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
    final isEditing = widget.existingPet != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Pet' : 'Add New Pet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Species selector
              Text(
                'What kind of pet?',
                style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _speciesOptions.map((species) {
                  final isSelected = _selectedSpecies == species['name'];
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: species['name'],
                    child: InkWell(
                      onTap: () =>
                          setState(() => _selectedSpecies = species['name']!),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 104,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : AppTheme.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryDark
                                : Colors.grey.shade300,
                            width: 1.2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primaryDark.withValues(
                                      alpha: 0.18,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              species['emoji']!,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                species['name']!,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.sora(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppTheme.white
                                      : AppTheme.textDark,
                                ),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.check,
                                color: AppTheme.white,
                                size: 14,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              Text(
                'Gender',
                style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                children: ['Male', 'Female'].map((gender) {
                  final isSelected = _selectedGender == gender;
                  return ChoiceChip(
                    label: Text(
                      gender,
                      style: AppTheme.sora(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppTheme.white
                            : const Color.fromARGB(255, 254, 254, 254),
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedGender = gender),
                    selectedColor: AppTheme.primaryDark,
                    backgroundColor: Theme.of(context).cardTheme.color,
                    checkmarkColor: AppTheme.white,
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.primaryDark
                          : Colors.grey.shade200,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Name
              PetCareTextField(
                label: 'Pet Name',
                hint: 'e.g., Buddy, Whiskers, Nemo',
                controller: _nameController,
                prefixIcon: Icons.pets,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter your pet\'s name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Breed
              PetCareTextField(
                label: 'Breed',
                hint: 'e.g., Golden Retriever, Siamese',
                controller: _breedController,
                prefixIcon: Icons.category_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter the breed';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Age
              PetCareTextField(
                label: 'Age (years)',
                hint: '0',
                controller: _ageController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.cake_outlined,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter the age';
                  }
                  if (int.tryParse(v.trim()) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: PetCareTextField(
                      label: 'Weight (kg)',
                      hint: 'e.g., 8.5',
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: Icons.monitor_weight_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PetCareTextField(
                      label: 'Height (cm)',
                      hint: 'e.g., 42',
                      controller: _heightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: Icons.height,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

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
                  textStyle: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_selectedImage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _selectedImage!.name,
                  style: AppTheme.sora(fontSize: 12, color: AppTheme.textLight),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),

              // Save button
              PrimaryButton(
                text: isEditing ? 'Update Pet' : 'Add Pet',
                isLoading: _isLoading,
                icon: isEditing ? Icons.check : Icons.add,
                onPressed: _savePet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
