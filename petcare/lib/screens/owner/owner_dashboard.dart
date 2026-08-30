import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';
import '../../services/image_upload_service.dart';
import 'add_pet_screen.dart';
import 'book_appointment_screen.dart';
import 'adoption_gallery_screen.dart';
import 'blog_screen.dart';
import 'edit_profile_screen.dart';
import 'feedback_screen.dart';
import 'health_screen.dart';
import 'notification_screen.dart';
import 'reschedule_appointment_screen.dart';
import 'store_screen.dart';
import 'shopping_screen.dart';
import 'pet_detail_screen.dart';
import '../shared/change_password_screen.dart';
import '../shared/contact_screen.dart';
import 'appointment_calendar_screen.dart';
import 'appointment_detail_screen.dart';
import '../shelter/donation_appeals_screen.dart';
import '../shared/pet_ai_chat_screen.dart';
import '../../widgets/floating_chat_button.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _HomeTab(onSwitchTab: (index) => setState(() => _currentTab = index)),
      const _MyPetsTab(),
      const _AppointmentsTab(),
      const _HealthTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const PawfectCareAppBarLogo(),
        actions: [
          IconButton(
            icon: const NotificationBadgeIcon(),
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => context.read<AuthService>().signOut(),
          ),
        ],
      ),
      body: Stack(
        children: [
          tabs[_currentTab],
          const FloatingChatButton(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) => setState(() => _currentTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'My Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Visits',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Health',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.onSwitchTab});
  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();
    return StreamBuilder<List<Pet>>(
      stream: firestore.watchPetsForUser(userId),
      builder: (context, petSnapshot) {
        final pets = petSnapshot.data ?? [];
        return StreamBuilder<List<Appointment>>(
          stream: firestore.watchAppointmentsForUser(userId),
          builder: (context, appointmentSnapshot) {
            final appointments = appointmentSnapshot.data ?? [];
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                Text(
                  'Good to see you,',
                  style: AppTheme.sora(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 3),
                Text(
                  'Pet parent',
                  style: AppTheme.sora(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                _WelcomeBanner(onAddPet: () => _openAddPet(context)),
                const SizedBox(height: 22),
                // Tappable metric tiles
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.pets,
                        value: '${pets.length}',
                        label: 'My pets',
                        onTap: () => _switchTab(context, 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.event_available,
                        value: '${appointments.length}',
                        label: 'Visits',
                        color: const Color(0xFF5B9BD5),
                        onTap: () => _switchTab(context, 2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Appointment stats summary
                if (appointments.isNotEmpty) ...[
                  Text(
                    'Appointment stats',
                    style: AppTheme.sora(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _AppointmentStatsSummary(appointments: appointments),
                  const SizedBox(height: 20),
                ],
                // Quick actions grid
                Text(
                  'Quick actions',
                  style: AppTheme.sora(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _QuickActionGrid(
                  actions: [
                    _QuickActionData(
                      icon: Icons.add_circle_outline,
                      label: 'Add a pet',
                      onTap: () => _openAddPet(context),
                    ),
                    _QuickActionData(
                      icon: Icons.calendar_month_outlined,
                      label: 'Book a visit',
                      onTap: () => _openBooking(context),
                    ),
                    _QuickActionData(
                      icon: Icons.storefront_outlined,
                      label: 'Services',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StoreScreen()),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Shop',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ShoppingScreen()),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.favorite_outline,
                      label: 'Adopt',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const AdoptionGalleryScreen()),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.article_outlined,
                      label: 'Blog',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const BlogScreen()),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.support_agent_outlined,
                      label: 'Contact',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ContactScreen()),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.volunteer_activism_outlined,
                      label: 'Donate',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const DonationAppealsScreen(showAll: true)),
                      ),
                    ),
                    _QuickActionData(
                      icon: Icons.chat_bubble_outline,
                      label: 'Pet Chat',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PetAiChatScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Pets section
                Row(
                  children: [
                    Text(
                      'Your pets',
                      style: AppTheme.sora(
                          fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    if (pets.isNotEmpty)
                      TextButton(
                        onPressed: () => _switchTab(context, 1),
                        child: const Text('See all'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (pets.isEmpty)
                  _EmptyPetsCard(onAddPet: () => _openAddPet(context))
                else
                  ...pets.take(3).map(
                        (pet) => _PetCard(
                          pet: pet,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => PetDetailScreen(pet: pet)),
                          ),
                        ),
                      ),
                const SizedBox(height: 20),
                // Donation appeals
                _DonationAppealsSection(),
                const SizedBox(height: 20),
                // Next visit
                if (appointments.isNotEmpty) ...[
                  Text(
                    'Next visit',
                    style: AppTheme.sora(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  _NextVisitCard(appointment: appointments.first),
                ],
              ],
            );
          },
        );
      },
    );
  }

  void _openAddPet(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const AddPetScreen()));

  void _openBooking(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const BookAppointmentScreen()));

  void _switchTab(BuildContext context, int index) {
    onSwitchTab(index);
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.onAddPet});
  final VoidCallback onAddPet;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
    decoration: BoxDecoration(
      color: AppTheme.primaryDark,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Every day is better\nwith a pet.',
                style: AppTheme.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Keep their care in one happy place.',
                style: AppTheme.sora(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
              const SizedBox(height: 15),
              TextButton.icon(
                onPressed: onAddPet,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Add a pet'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.darkGreenBg,
                  backgroundColor: AppTheme.primaryLight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.favorite_rounded,
          color: AppTheme.primaryLight,
          size: 66,
        ),
      ],
    ),
  );
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    this.color = AppTheme.primaryLight,
    this.onTap,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: onTap != null
              ? color.withValues(alpha: 0.35)
              : AppTheme.primaryLight.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTheme.sora(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.white,
                  ),
                ),
                Text(
                  label,
                  style: AppTheme.sora(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right,
              color: AppTheme.primaryLight.withValues(alpha: 0.5),
              size: 20,
            ),
        ],
      ),
    ),
  );
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _QuickActionGrid extends StatelessWidget {
  const _QuickActionGrid({required this.actions});
  final List<_QuickActionData> actions;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.0,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return InkWell(
          onTap: action.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.primaryLight.withValues(alpha: 0.15),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    action.icon,
                    color: AppTheme.primaryLight,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  action.label,
                  style: AppTheme.sora(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyPetsCard extends StatelessWidget {
  const _EmptyPetsCard({required this.onAddPet});
  final VoidCallback onAddPet;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppTheme.primaryLight.withValues(alpha: 0.15),
      ),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.pets_outlined,
          color: AppTheme.primaryLight,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Your pet family starts here.',
            style: AppTheme.sora(
              fontSize: 13,
              color: Colors.white70,
            ),
          ),
        ),
        TextButton(
          onPressed: onAddPet,
          child: const Text('Add'),
        ),
      ],
    ),
  );
}

class _NextVisitCard extends StatelessWidget {
  const _NextVisitCard({this.appointment});
  final Appointment? appointment;

  @override
  Widget build(BuildContext context) {
    final date = appointment?.dateTime;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.primaryLight.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              color: AppTheme.primaryLight,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment == null
                      ? 'No visits scheduled'
                      : (appointment!.reason.isEmpty
                            ? 'Vet visit'
                            : appointment!.reason),
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  appointment == null
                      ? 'Your upcoming appointments will appear here.'
                      : '${date!.day}/${date.month}/${date.year}',
                  style: AppTheme.sora(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentStatsSummary extends StatelessWidget {
  const _AppointmentStatsSummary({required this.appointments});
  final List<Appointment> appointments;

  @override
  Widget build(BuildContext context) {
    final pending = appointments.where((a) => a.status.toLowerCase() == 'pending').length;
    final confirmed = appointments.where((a) => a.status.toLowerCase() == 'confirmed').length;
    final completed = appointments.where((a) => a.status.toLowerCase() == 'completed').length;
    final cancelled = appointments.where((a) => a.status.toLowerCase() == 'cancelled').length;

    return Row(
      children: [
        Expanded(
          child: _StatTile(label: 'Pending', value: '$pending', color: Colors.orange),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(label: 'Confirmed', value: '$confirmed', color: AppTheme.primaryLight),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(label: 'Completed', value: '$completed', color: const Color(0xFF5B9BD5)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(label: 'Cancelled', value: '$cancelled', color: Colors.red),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: AppTheme.sora(fontSize: 20, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.sora(fontSize: 10, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

// ═════════════════════════════════════════════════════════════════════
// TAB: My Pets
// ═════════════════════════════════════════════════════════════════════
class _DonationAppealsSection extends StatelessWidget {
  const _DonationAppealsSection();

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return StreamBuilder<List<DonationAppeal>>(
      stream: firestore.watchAllDonationAppeals(),
      builder: (context, snapshot) {
        final appeals = snapshot.data ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Donation appeals',
                  style: AppTheme.sora(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DonationAppealsScreen(showAll: true),
                    ),
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (appeals.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.primaryLight.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_outlined,
                        color: AppTheme.primaryLight,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No active donation appeals right now.',
                        style: AppTheme.sora(fontSize: 13, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...appeals.take(2).map((appeal) => _DonationAppealMiniCard(appeal: appeal)),
          ],
        );
      },
    );
  }
}

class _DonationAppealMiniCard extends StatelessWidget {
  const _DonationAppealMiniCard({required this.appeal});
  final DonationAppeal appeal;

  @override
  Widget build(BuildContext context) {
    final progress = appeal.goalAmount > 0
        ? (appeal.currentAmount / appeal.goalAmount).clamp(0.0, 1.0)
        : 0.0;
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const DonationAppealsScreen(showAll: true),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (appeal.isUrgent ? Colors.orange : AppTheme.primaryLight)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  appeal.isUrgent ? Icons.priority_high : Icons.volunteer_activism,
                  color: appeal.isUrgent ? Colors.orange : AppTheme.primaryLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            appeal.title,
                            style: AppTheme.sora(fontSize: 14, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (appeal.isUrgent)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'URGENT',
                              style: AppTheme.sora(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.orange),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appeal.shelterName,
                      style: AppTheme.sora(fontSize: 11, color: AppTheme.primaryLight),
                    ),
                    if (appeal.goalAmount > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 4,
                                backgroundColor: AppTheme.cardDark,
                                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryLight),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: AppTheme.sora(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryLight),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: AppTheme.primaryLight.withValues(alpha: 0.5),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyPetsTab extends StatefulWidget {
  const _MyPetsTab();

  @override
  State<_MyPetsTab> createState() => _MyPetsTabState();
}

class _MyPetsTabState extends State<_MyPetsTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<Pet>>(
      stream: firestore.watchPetsForUser(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        var pets = snapshot.data ?? [];
        final query = _searchController.text.toLowerCase();
        if (query.isNotEmpty) {
          pets = pets.where((pet) {
            return pet.name.toLowerCase().contains(query) ||
                pet.species.toLowerCase().contains(query) ||
                pet.breed.toLowerCase().contains(query);
          }).toList();
        }

        if (pets.isEmpty && query.isEmpty) {
          return EmptyState(
            icon: Icons.pets,
            title: 'No Pets Yet',
            subtitle: 'Add your first furry (or scaly!) friend',
            actionText: 'Add Pet',
            onAction: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddPetScreen())),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Search by name, breed, or species',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
            SectionHeader(
              title: 'My Pets (${pets.length})',
              actionText: '+ Add',
              onAction: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AddPetScreen())),
            ),
            Expanded(
              child: pets.isEmpty
                  ? const Center(child: Text('No pets match your search.'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: pets.length,
                      itemBuilder: (context, index) {
                        final pet = pets[index];
                        return _PetCard(
                          pet: pet,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PetDetailScreen(pet: pet),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.onTap});
  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _PetThumbnail(pet: pet),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: AppTheme.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pet.species} • ${pet.breed}',
                      style: AppTheme.sora(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pet.age} ${pet.age == 1 ? 'year' : 'years'} old',
                      style: AppTheme.sora(
                        fontSize: 12,
                        color: AppTheme.primaryLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (action) async {
                  if (action == 'edit') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => AddPetScreen(existingPet: pet)),
                    );
                  } else if (action == 'delete') {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete pet?'),
                        content: Text(
                            'This will permanently remove ${pet.name}.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancel')),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.red),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await FirestoreService().deletePet(pet.petId);
                    }
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetThumbnail extends StatelessWidget {
  const _PetThumbnail({required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    if (pet.photoUrl.isEmpty) {
      return PetAvatar(species: pet.species, radius: 30);
    }
    return ClipOval(
      child: Image.network(
        ImageUploadService.maybeProxy(pet.photoUrl),
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => PetAvatar(species: pet.species, radius: 30),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Appointments
// ═════════════════════════════════════════════════════════════════════
class _AppointmentsTab extends StatelessWidget {
  const _AppointmentsTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<Appointment>>(
      stream: firestore.watchAppointmentsForUser(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final appointments = snapshot.data ?? [];

        if (appointments.isEmpty) {
          return EmptyState(
            icon: Icons.calendar_today,
            title: 'No Appointments',
            subtitle: 'Book a vet appointment for your pet',
            actionText: 'Coming Soon',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const BookAppointmentScreen()),
            ),
          );
        }

        return Column(
          children: [
            // Calendar toggle button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Appointments (${appointments.length})',
                      style: AppTheme.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined),
                    tooltip: 'Calendar view',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AppointmentCalendarScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appt = appointments[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AppointmentDetailScreen(appointment: appt),
                        ),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: _statusColor(
                          appt.status,
                        ).withValues(alpha: 0.15),
                        child: Icon(
                          Icons.calendar_today,
                          color: _statusColor(appt.status),
                          size: 20,
                        ),
                      ),
                      title: Text(
                        appt.reason.isEmpty ? 'Vet Visit' : appt.reason,
                        style: AppTheme.sora(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${appt.dateTime.day}/${appt.dateTime.month}/${appt.dateTime.year} | ${appt.status}\nTap to view visit details',
                        style: AppTheme.sora(fontSize: 13),
                      ),
                      isThreeLine: true,
                      trailing:
                          appt.status.toLowerCase() == 'pending' ||
                              appt.status.toLowerCase() == 'confirmed'
                          ? PopupMenuButton<String>(
                              onSelected: (status) async {
                                if (status == 'reschedule') {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          RescheduleAppointmentScreen(
                                            appointment: appt,
                                          ),
                                    ),
                                  );
                                  return;
                                }
                                try {
                                  await firestore.updateAppointmentStatus(
                                    appointment: appt,
                                    status: status,
                                    actorId: userId,
                                  );
                                } catch (error) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(error.toString())),
                                    );
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'reschedule',
                                  child: Text('Reschedule appointment'),
                                ),
                                PopupMenuItem(
                                  value: 'cancelled',
                                  child: Text('Cancel appointment'),
                                ),
                              ],
                            )
                          : Text(
                              appt.status,
                              style: AppTheme.sora(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _statusColor(appt.status),
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppTheme.primaryLight;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _HealthTab extends StatelessWidget {
  const _HealthTab();

  @override
  Widget build(BuildContext context) => const HealthScreen();
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Profile
// ═════════════════════════════════════════════════════════════════════
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;

    return FutureBuilder<Map<String, dynamic>?>(
      future: auth.getUserProfile(),
      builder: (context, snapshot) {
        final profile = snapshot.data;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            // Avatar
            const Center(child: PawfectLogo(size: 80)),
            const SizedBox(height: 16),
            Text(
              profile?['name'] ?? 'Pet Owner',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? '',
              style: AppTheme.sora(fontSize: 14, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Pet Owner',
                style: AppTheme.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryLight,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Profile info
            _profileTile(Icons.person_outline, 'Name', profile?['name'] ?? '-'),
            _profileTile(
              Icons.email_outlined,
              'Email',
              profile?['email'] ?? '-',
            ),
            _profileTile(
              Icons.phone_outlined,
              'Phone',
              profile?['phone'] ?? '-',
            ),

            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: profile == null
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(profile: profile),
                      ),
                    ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const FeedbackScreen())),
              icon: const Icon(Icons.feedback_outlined),
              label: const Text('Send feedback'),
            ),

            const SizedBox(height: 32),

            // Logout
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
              icon: const Icon(Icons.lock_reset_outlined),
              label: const Text('Change password'),
            ),
            OutlinedButton.icon(
              onPressed: () => auth.signOut(),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: Text(
                'Sign Out',
                style: AppTheme.sora(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _profileTile(IconData icon, String label, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryLight),
        title: Text(
          label,
          style: AppTheme.sora(fontSize: 12, color: Colors.white70),
        ),
        subtitle: Text(
          value,
          style: AppTheme.sora(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
