import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedPetId;
  String? _selectedVetId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _selectedDate = date);
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null && mounted) setState(() => _selectedTime = time);
  }

  Future<void> _book() async {
    if (!_formKey.currentState!.validate() ||
        _selectedPetId == null ||
        _selectedVetId == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all appointment details.'),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    final ownerId = context.read<AuthService>().currentUser?.uid ?? '';
    final date = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    try {
      await FirestoreService().saveAppointment(
        Appointment(
          appId: '',
          ownerId: ownerId,
          vetId: _selectedVetId!,
          petId: _selectedPetId!,
          dateTime: date,
          reason: _reasonController.text.trim(),
          status: 'pending',
          notes: _notesController.text.trim(),
        ),
      );
      await FirestoreService().addNotification(
        userId: ownerId,
        title: 'Appointment requested',
        body: 'Your visit request has been sent to the veterinarian.',
      );
      await FirestoreService().addNotification(
        userId: _selectedVetId!,
        sourceId: ownerId,
        title: 'New appointment request',
        body: 'A pet owner has requested an appointment with you.',
      );
      await NotificationService.instance.show(
        title: 'Appointment requested',
        body: 'Your PawfectCare visit request was sent successfully.',
      );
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment request sent successfully.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ownerId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: StreamBuilder<List<Pet>>(
        stream: firestore.watchPetsForUser(ownerId),
        builder: (context, petSnapshot) => StreamBuilder<List<User>>(
          stream: firestore.watchVeterinarians(),
          builder: (context, vetSnapshot) {
            final pets = petSnapshot.data ?? [];
            final vets = vetSnapshot.data ?? [];
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Schedule a visit',
                    style: AppTheme.sora(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose a pet, veterinarian, and preferred time.',
                    style: AppTheme.sora(
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                  ),
                  const SizedBox(height: 28),
                  DropdownButtonFormField<String>(
                    initialValue: pets.any((pet) => pet.petId == _selectedPetId)
                        ? _selectedPetId
                        : null,
                    dropdownColor: AppTheme.white,
                    style: AppTheme.sora(color: AppTheme.textDark),
                    decoration: const InputDecoration(
                      labelText: 'Pet',
                      prefixIcon: Icon(Icons.pets_outlined),
                    ),
                    items: pets
                        .map(
                          (pet) => DropdownMenuItem<String>(
                            value: pet.petId,
                            child: Text(pet.name),
                          ),
                        )
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (petId) => setState(() => _selectedPetId = petId),
                    validator: (_) =>
                        _selectedPetId == null ? 'Select a pet' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: vets.any((vet) => vet.uid == _selectedVetId)
                        ? _selectedVetId
                        : null,
                    dropdownColor: AppTheme.white,
                    style: AppTheme.sora(color: AppTheme.textDark),
                    decoration: const InputDecoration(
                      labelText: 'Veterinarian',
                      prefixIcon: Icon(Icons.medical_services_outlined),
                    ),
                    items: vets
                        .map(
                          (vet) => DropdownMenuItem<String>(
                            value: vet.uid,
                            child: Text(vet.name),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (context) => vets
                        .map(
                          (vet) => Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              vet.name,
                              style: AppTheme.sora(
                                color: AppTheme.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (vetId) => setState(() => _selectedVetId = vetId),
                    validator: (_) =>
                        _selectedVetId == null ? 'Select a veterinarian' : null,
                  ),
                  if (vets.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No veterinarians are currently registered.',
                      style: AppTheme.sora(
                        fontSize: 12,
                        color: AppTheme.errorRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _DateButton(
                          icon: Icons.calendar_today_outlined,
                          label: _selectedDate == null
                              ? 'Choose date'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          onTap: _selectDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateButton(
                          icon: Icons.schedule_outlined,
                          label:
                              _selectedTime?.format(context) ?? 'Choose time',
                          onTap: _selectTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PetCareTextField(
                    label: 'Reason for visit',
                    hint: 'e.g., Annual check-up',
                    controller: _reasonController,
                    prefixIcon: Icons.notes_outlined,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a reason'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  PetCareTextField(
                    label: 'Medical concerns or notes',
                    hint: 'Optional details for the veterinarian',
                    controller: _notesController,
                    prefixIcon: Icons.note_alt_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 30),
                  PrimaryButton(
                    text: 'Request Appointment',
                    icon: Icons.event_available,
                    isLoading: _isLoading,
                    onPressed: vets.isEmpty || pets.isEmpty ? null : _book,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 18),
    label: Text(label, overflow: TextOverflow.ellipsis),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      foregroundColor: AppTheme.primaryDark,
      textStyle: AppTheme.sora(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
