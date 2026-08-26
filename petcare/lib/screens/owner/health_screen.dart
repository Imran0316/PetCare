import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ownerId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Health tracking')),
      body: StreamBuilder<List<Pet>>(
        stream: firestore.watchPetsForUser(ownerId),
        builder: (context, snapshot) {
          final pets = snapshot.data ?? [];
          if (pets.isEmpty) {
            return const Center(
              child: Text('Add a pet to start tracking health.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: pets.map((pet) => _PetHealthCard(pet: pet)).toList(),
          );
        },
      ),
    );
  }
}

class _PetHealthCard extends StatelessWidget {
  const _PetHealthCard({required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<MedicalRecord>>(
      stream: FirestoreService().watchMedicalRecordsForPet(pet.petId),
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_outline,
                      color: AppTheme.primaryDark,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      pet.name,
                      style: AppTheme.sora(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (records.isEmpty)
                  const Text('No medical records yet.')
                else
                  ...records.map(
                    (record) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        record.diagnosis.isEmpty
                            ? 'Health visit'
                            : record.diagnosis,
                      ),
                      subtitle: Text(
                        '${record.visitDate.day}/${record.visitDate.month}/${record.visitDate.year}\n${record.prescription}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
