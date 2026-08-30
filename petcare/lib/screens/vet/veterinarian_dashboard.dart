import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'vet_appointment_calendar_screen.dart';
import 'vet_availability_screen.dart';
import 'complete_visit_screen.dart';
import '../owner/notification_screen.dart';
import '../shared/change_password_screen.dart';
import '../shared/contact_screen.dart';
import '../shared/blog_management_screen.dart';
import '../shelter/donation_appeals_screen.dart';
import '../shared/pet_ai_chat_screen.dart';
import '../../widgets/floating_chat_button.dart';

class VeterinarianDashboard extends StatefulWidget {
  const VeterinarianDashboard({super.key});

  @override
  State<VeterinarianDashboard> createState() => _VeterinarianDashboardState();
}

class _VeterinarianDashboardState extends State<VeterinarianDashboard> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const _OverviewTab(),
      const _ScheduleTab(),
      const _VetProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const PawfectCareAppBarLogo(),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const NotificationBadgeIcon(),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthService>().signOut(),
          ),
          const SizedBox(width: 6),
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
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Schedule',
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

class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    return StreamBuilder<List<Appointment>>(
      stream: FirestoreService().watchAppointmentsForVet(vetId),
      builder: (context, snapshot) {
        final appointments = snapshot.data ?? [];
        final pending = appointments
            .where((item) => item.status.toLowerCase() == 'pending')
            .length;
        final confirmed = appointments
            .where((item) => item.status.toLowerCase() == 'confirmed')
            .length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Text(
              'Good morning,',
              style: AppTheme.sora(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 3),
            Text(
              'Doctor',
              style: AppTheme.sora(fontSize: 27, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            _HeroPanel(appointmentCount: appointments.length),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.event_available,
                    value: '$confirmed',
                    label: 'Confirmed',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.pending_actions,
                    value: '$pending',
                    label: 'Pending',
                    color: const Color(0xFFE8A735),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Today\'s patients',
              style: AppTheme.sora(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (appointments.isEmpty)
              const EmptyState(
                icon: Icons.event_available,
                title: 'Your schedule is clear',
                subtitle: 'Assigned appointments will appear here.',
                actionText: 'All clear',
              )
            else
              ...appointments
                  .take(3)
                  .map(
                    (appointment) =>
                        _AppointmentCard(appointment: appointment),
                  ),
          ],
        );
      },
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.appointmentCount});
  final int appointmentCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 20, 18, 20),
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
                'Care starts with\nbeing present.',
                style: AppTheme.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$appointmentCount appointments assigned to you',
                style: AppTheme.sora(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.health_and_safety_outlined,
          color: AppTheme.primaryLight,
          size: 64,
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
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppTheme.primaryLight.withValues(alpha: 0.15),
      ),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTheme.sora(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.white,
              ),
            ),
            Text(
              label,
              style: AppTheme.sora(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab();

  @override
  Widget build(BuildContext context) {
    final vetId = context.read<AuthService>().currentUser?.uid ?? '';
    return StreamBuilder<List<Appointment>>(
      stream: FirestoreService().watchAppointmentsForVet(vetId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final appointments = snapshot.data ?? [];
        if (appointments.isEmpty) {
          return const EmptyState(
            icon: Icons.event_note_outlined,
            title: 'No appointments yet',
            subtitle:
                'Appointments assigned to you will show up here.',
            actionText: 'All clear',
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Schedule (${appointments.length})',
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
                        builder: (_) => const VetAppointmentCalendarScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 32),
                children: appointments
                    .map((appointment) =>
                        _AppointmentCard(appointment: appointment))
                    .toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        appointment.status.toLowerCase() == 'confirmed' ||
            appointment.status.toLowerCase() == 'completed'
        ? AppTheme.primaryLight
        : const Color(0xFFE8A735);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(Icons.pets, color: statusColor, size: 22),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.reason.isEmpty
                        ? 'Pet consultation'
                        : appointment.reason,
                    style: AppTheme.sora(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${appointment.dateTime.day}/${appointment.dateTime.month}/${appointment.dateTime.year}',
                    style: AppTheme.sora(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            if (appointment.status.toLowerCase() == 'completed')
              const Icon(
                Icons.check_circle,
                color: AppTheme.primaryLight,
                size: 20,
              )
            else
              PopupMenuButton<String>(
                onSelected: (status) async {
                  if (status == 'complete') {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CompleteVisitScreen(appointment: appointment),
                      ),
                    );
                    return;
                  }
                  try {
                    await FirestoreService().updateAppointmentStatus(
                      appointment: appointment,
                      status: status,
                      actorId:
                          context.read<AuthService>().currentUser?.uid ?? '',
                    );
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(
                          content: Text(error.toString())));
                    }
                  }
                },
                itemBuilder: (_) => [
                  if (appointment.status.toLowerCase() == 'pending')
                    const PopupMenuItem(
                      value: 'confirmed',
                      child: Text('Confirm'),
                    ),
                  if (appointment.status.toLowerCase() == 'pending')
                    const PopupMenuItem(
                      value: 'rejected',
                      child: Text('Reject'),
                    ),
                  if (appointment.status.toLowerCase() == 'confirmed')
                    const PopupMenuItem(
                      value: 'complete',
                      child: Text('Complete'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _VetProfileTab extends StatelessWidget {
  const _VetProfileTab();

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
            const SizedBox(height: 18),
            const Center(child: PawfectLogo(size: 78)),
            const SizedBox(height: 15),
            Text(
              profile?['name'] ?? 'Veterinarian',
              textAlign: TextAlign.center,
              style: AppTheme.sora(fontSize: 21, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              user?.email ?? '',
              textAlign: TextAlign.center,
              style: AppTheme.sora(fontSize: 12, color: Colors.white70),
            ),
            const SizedBox(height: 28),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.medical_services_outlined,
                  color: AppTheme.primaryLight,
                ),
                title: Text(
                  'Role',
                  style: AppTheme.sora(fontSize: 11, color: Colors.white70),
                ),
                subtitle: Text(
                  'Veterinarian',
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.email_outlined,
                  color: AppTheme.primaryLight,
                ),
                title: Text(
                  'Email',
                  style: AppTheme.sora(fontSize: 11, color: Colors.white70),
                ),
                subtitle: Text(
                  profile?['email'] ?? user?.email ?? '-',
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.phone_outlined,
                  color: AppTheme.primaryLight,
                ),
                title: Text(
                  'Phone',
                  style: AppTheme.sora(fontSize: 11, color: Colors.white70),
                ),
                subtitle: Text(
                  profile?['phone'] ?? '-',
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const VetAvailabilityScreen(),
                ),
              ),
              icon: const Icon(Icons.schedule_outlined),
              label: const Text('Manage availability'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const BlogManagementScreen(),
                ),
              ),
              icon: const Icon(Icons.article_outlined),
              label: const Text('Manage blog articles'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ChangePasswordScreen()),
              ),
              icon: const Icon(Icons.lock_reset_outlined),
              label: const Text('Change password'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const DonationAppealsScreen(showAll: true)),
              ),
              icon: const Icon(Icons.volunteer_activism_outlined),
              label: const Text('Donation appeals'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const PetAiChatScreen()),
              ),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Pet AI Chat'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ContactScreen())),
              icon: const Icon(Icons.support_agent_outlined),
              label: const Text('Contact PawfectCare'),
            ),
            OutlinedButton.icon(
              onPressed: auth.signOut,
              icon: const Icon(Icons.logout, color: AppTheme.errorRed),
              label: Text(
                'Sign Out',
                style: AppTheme.sora(
                  color: AppTheme.errorRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
