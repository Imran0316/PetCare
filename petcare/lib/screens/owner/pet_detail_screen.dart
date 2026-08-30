import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../services/image_upload_service.dart';
import '../../widgets/shared_widgets.dart';
import 'add_pet_screen.dart';

class PetDetailScreen extends StatelessWidget {
  const PetDetailScreen({super.key, required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          IconButton(
            tooltip: 'Edit pet',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AddPetScreen(existingPet: pet)),
            ),
          ),
          IconButton(
            tooltip: 'Delete pet',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete pet?'),
                  content: Text('This will permanently remove ${pet.name} and all its health records.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await FirestoreService().deletePet(pet.petId);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(child: _PetPhoto(pet: pet, size: 150)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              pet.name,
              style: AppTheme.sora(fontSize: 25, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              '${pet.species} | ${pet.breed}',
              style: AppTheme.sora(color: AppTheme.textLight),
            ),
          ),
          const SizedBox(height: 24),
          _InfoGrid(pet: pet),
          const SizedBox(height: 24),
          Text(
            'Health history',
            style: AppTheme.sora(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<MedicalRecord>>(
            stream: FirestoreService().watchMedicalRecordsForPet(pet.petId),
            builder: (context, snapshot) {
              final records = snapshot.data ?? [];
              if (records.isEmpty) {
                return const _EmptyDetail(text: 'No health records yet.');
              }
              return Column(
                children: records
                    .map(
                      (record) => Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.favorite_outline,
                            color: AppTheme.primaryDark,
                          ),
                          title: Text(record.recordType),
                          subtitle: Text(
                            '${record.diagnosis}\n${record.visitDate.day}/${record.visitDate.month}/${record.visitDate.year}',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      _Info(label: 'Age', value: '${pet.age} years'),
      _Info(label: 'Gender', value: pet.gender),
      _Info(
        label: 'Weight',
        value: pet.weightKg == null ? 'Not added' : '${pet.weightKg} kg',
      ),
      _Info(
        label: 'Height',
        value: pet.heightCm == null ? 'Not added' : '${pet.heightCm} cm',
      ),
    ],
  );
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 50) / 2,
    child: Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.sora(fontSize: 11, color: AppTheme.textLight),
            ),
            const SizedBox(height: 5),
            Text(value, style: AppTheme.sora(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}

class _PetPhoto extends StatelessWidget {
  const _PetPhoto({required this.pet, required this.size});
  final Pet pet;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (pet.photoUrl.isEmpty) {
      return PetAvatar(species: pet.species, radius: size / 2);
    }
    return ClipOval(
      child: Image.network(
        ImageUploadService.maybeProxy(pet.photoUrl),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            PetAvatar(species: pet.species, radius: size / 2),
      ),
    );
  }
}

class _EmptyDetail extends StatelessWidget {
  const _EmptyDetail({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Text(text, style: AppTheme.sora(color: AppTheme.textLight)),
  );
}
