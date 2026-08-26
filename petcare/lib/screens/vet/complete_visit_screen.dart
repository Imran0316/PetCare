import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class CompleteVisitScreen extends StatefulWidget {
  const CompleteVisitScreen({super.key, required this.appointment});
  final Appointment appointment;

  @override
  State<CompleteVisitScreen> createState() => _CompleteVisitScreenState();
}

class _CompleteVisitScreenState extends State<CompleteVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  final _prescriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }

  Future<void> _completeVisit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();
    try {
      await firestore.saveMedicalRecord(
        MedicalRecord(
          recordId: '',
          petId: widget.appointment.petId,
          vetId: vetId,
          visitDate: widget.appointment.dateTime,
          diagnosis: _diagnosisController.text.trim(),
          prescription: _prescriptionController.text.trim(),
        ),
      );
      await firestore.updateAppointment(
        Appointment(
          appId: widget.appointment.appId,
          ownerId: widget.appointment.ownerId,
          vetId: widget.appointment.vetId,
          petId: widget.appointment.petId,
          dateTime: widget.appointment.dateTime,
          reason: widget.appointment.reason,
          status: 'completed',
        ),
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
      const SnackBar(content: Text('Visit completed successfully.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Complete Visit')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Add medical record',
            style: AppTheme.sora(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Record your findings before completing this appointment.',
            style: AppTheme.sora(fontSize: 13, color: AppTheme.textLight),
          ),
          const SizedBox(height: 28),
          PetCareTextField(
            label: 'Diagnosis',
            hint: 'Enter diagnosis or observations',
            controller: _diagnosisController,
            prefixIcon: Icons.assignment_outlined,
            maxLines: 3,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a diagnosis'
                : null,
          ),
          const SizedBox(height: 16),
          PetCareTextField(
            label: 'Prescription / care plan',
            hint: 'Enter medication or follow-up care',
            controller: _prescriptionController,
            prefixIcon: Icons.medication_outlined,
            maxLines: 3,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a prescription or care plan'
                : null,
          ),
          const SizedBox(height: 30),
          PrimaryButton(
            text: 'Complete Visit',
            icon: Icons.check_circle_outline,
            isLoading: _isLoading,
            onPressed: _completeVisit,
          ),
        ],
      ),
    ),
  );
}
