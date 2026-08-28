import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class DonationAppealsScreen extends StatelessWidget {
  const DonationAppealsScreen({super.key, this.showAll = false});
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Appeals'),
        actions: [
          if (!showAll)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Create appeal',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CreateDonationAppealScreen(),
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder<List<DonationAppeal>>(
        stream: showAll
            ? firestore.watchAllDonationAppeals()
            : firestore.watchDonationAppealsForShelter(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final appeals = snapshot.data ?? [];
          if (appeals.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_outlined,
                      size: 56,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    showAll ? 'No active appeals' : 'No appeals yet',
                    style: AppTheme.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    showAll
                        ? 'Shelters will post donation appeals here.'
                        : 'Create your first donation appeal to ask for support.',
                    style: AppTheme.sora(
                      fontSize: 14,
                      color: AppTheme.textLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!showAll) ...[
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const CreateDonationAppealScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Create Appeal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: AppTheme.white,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: appeals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final appeal = appeals[index];
              return _AppealCard(appeal: appeal, showAll: showAll);
            },
          );
        },
      ),
    );
  }
}

class _AppealCard extends StatelessWidget {
  const _AppealCard({required this.appeal, this.showAll = false});
  final DonationAppeal appeal;
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final progress = appeal.goalAmount > 0
        ? (appeal.currentAmount / appeal.goalAmount).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (appeal.isUrgent ? Colors.orange : AppTheme.primaryLight)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    appeal.isUrgent
                        ? Icons.priority_high
                        : Icons.volunteer_activism,
                    color: appeal.isUrgent ? Colors.orange : AppTheme.primaryLight,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appeal.title,
                        style: AppTheme.sora(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        appeal.shelterName,
                        style: AppTheme.sora(
                          fontSize: 12,
                          color: AppTheme.primaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (appeal.isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'URGENT',
                      style: AppTheme.sora(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            ),
            if (appeal.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                appeal.description,
                style: AppTheme.sora(
                  fontSize: 13,
                  color: Colors.white70,
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            // Category
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                appeal.category,
                style: AppTheme.sora(
                  fontSize: 11,
                  color: AppTheme.primaryLight,
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Progress bar
            if (appeal.goalAmount > 0) ...[
              Row(
                children: [
                  Text(
                    '\$${appeal.currentAmount.toStringAsFixed(0)}',
                    style: AppTheme.sora(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  Text(
                    ' / \$${appeal.goalAmount.toStringAsFixed(0)}',
                    style: AppTheme.sora(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: AppTheme.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: AppTheme.cardDark,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryLight,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            // Donate button (for owners viewing all appeals)
            if (showAll)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showDonateDialog(context),
                  icon: const Icon(Icons.favorite_outline, size: 18),
                  label: const Text('Donate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryDark,
                    foregroundColor: AppTheme.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showDonateDialog(BuildContext context) {
    final amountController = TextEditingController();
    final messageController = TextEditingController();
    double selectedAmount = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Support: ${appeal.title}',
                  style: AppTheme.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Every contribution helps!',
                  style: AppTheme.sora(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                // Quick amount buttons
                Text(
                  'Select amount',
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [5, 10, 25, 50, 100].map((amount) {
                    final isSelected = selectedAmount == amount.toDouble();
                    return GestureDetector(
                      onTap: () {
                        setSheetState(() {
                          selectedAmount = amount.toDouble();
                          amountController.text = amount.toString();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryLight
                              : AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          '\$$amount',
                          style: AppTheme.sora(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Custom amount (\$)',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      setSheetState(() => selectedAmount = parsed);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Leave a message (optional)',
                    labelText: 'Message',
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final amount = double.tryParse(
                        amountController.text.trim(),
                      );
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter a valid amount.'),
                          ),
                        );
                        return;
                      }

                      final auth = context.read<AuthService>();
                      final userId = auth.currentUser?.uid ?? '';
                      final userProfile = await auth.getUserProfile();
                      final donorName =
                          userProfile?['name'] as String? ?? 'Anonymous';

                      await FirestoreService().saveDonation(
                        Donation(
                          donationId: '',
                          appealId: appeal.appealId,
                          donorId: userId,
                          donorName: donorName,
                          amount: amount,
                          message: messageController.text.trim(),
                        ),
                      );

                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Thank you for your \$${amount.toStringAsFixed(2)} donation! 💚',
                            ),
                            backgroundColor: AppTheme.primaryDark,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDark,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Donate',
                      style: AppTheme.sora(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Create Donation Appeal Screen (Shelter only)
// ═══════════════════════════════════════════════════════════════════
class CreateDonationAppealScreen extends StatefulWidget {
  const CreateDonationAppealScreen({super.key});

  @override
  State<CreateDonationAppealScreen> createState() =>
      _CreateDonationAppealScreenState();
}

class _CreateDonationAppealScreenState extends State<CreateDonationAppealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _goalController = TextEditingController();
  String _category = 'Food & Supplies';
  bool _isUrgent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final auth = context.read<AuthService>();
    final userId = auth.currentUser?.uid ?? '';
    final userProfile = await auth.getUserProfile();
    final shelterName = userProfile?['name'] as String? ?? 'Shelter';
    final firestore = FirestoreService();

    await firestore.saveDonationAppeal(
      DonationAppeal(
        appealId: '',
        shelterId: userId,
        shelterName: shelterName,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        goalAmount:
            double.tryParse(_goalController.text.trim()) ?? 0,
        isUrgent: _isUrgent,
      ),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation appeal created! 💚'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Donation Appeal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('💚', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ask for donations to support your shelter\'s needs.',
                      style: AppTheme.sora(
                        fontSize: 13,
                        color: AppTheme.primaryLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PetCareTextField(
              label: 'Appeal Title',
              hint: 'e.g., Winter Food Drive, Medical Supplies Needed',
              controller: _titleController,
              prefixIcon: Icons.campaign_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 16),
            // Category
            Text(
              'Category',
              style: AppTheme.sora(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Food & Supplies',
                'Medical',
                'Shelter Renovation',
                'Emergency',
                'General',
              ].map((cat) {
                final isSelected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _category = cat),
                  selectedColor: AppTheme.primaryDark,
                  labelStyle: AppTheme.sora(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Description',
              hint: 'Tell potential donors why this appeal matters...',
              controller: _descriptionController,
              prefixIcon: Icons.description_outlined,
              maxLines: 4,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Write a description' : null,
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Fundraising Goal (\$)',
              hint: '0',
              controller: _goalController,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.savings_outlined,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter a goal';
                if (double.tryParse(v.trim()) == null) return 'Invalid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(
                'Mark as urgent',
                style: AppTheme.sora(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                _isUrgent
                    ? 'This appeal will be highlighted'
                    : 'Standard priority',
                style: AppTheme.sora(fontSize: 12, color: Colors.white70),
              ),
              value: _isUrgent,
              onChanged: (v) => setState(() => _isUrgent = v),
              activeThumbColor: AppTheme.primaryDark,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              text: 'Create Appeal',
              isLoading: _isLoading,
              icon: Icons.volunteer_activism,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
