import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  final _photoUrlController = TextEditingController();

  String _selectedSpecies = 'Dog';
  bool _isLoading = false;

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
      _photoUrlController.text = pet.photoUrl;
      _selectedSpecies = pet.species;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    final pet = Pet(
      petId: widget.existingPet?.petId ?? '',
      ownerId: userId,
      name: _nameController.text.trim(),
      species: _selectedSpecies,
      breed: _breedController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      photoUrl: _photoUrlController.text.trim(),
    );

    await firestore.savePet(pet);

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
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Pet' : 'Add New Pet'),
      ),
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
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _speciesOptions.map((species) {
                  final isSelected = _selectedSpecies == species['name'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedSpecies = species['name']!),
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
                            species['emoji']!,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            species['name']!,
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

              // Photo URL (optional)
              PetCareTextField(
                label: 'Photo URL (optional)',
                hint: 'https://example.com/photo.jpg',
                controller: _photoUrlController,
                keyboardType: TextInputType.url,
                prefixIcon: Icons.photo_outlined,
              ),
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
