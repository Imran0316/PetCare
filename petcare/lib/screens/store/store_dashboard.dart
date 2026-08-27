import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';
import 'add_service_screen.dart';
import '../owner/notification_screen.dart';
import '../shared/change_password_screen.dart';
import '../shared/contact_screen.dart';

class StoreDashboard extends StatefulWidget {
  const StoreDashboard({super.key});

  @override
  State<StoreDashboard> createState() => _StoreDashboardState();
}

class _StoreDashboardState extends State<StoreDashboard> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _ServicesTab(),
      const _StatsTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏪 '),
            Text(
              'PawfectCare Store',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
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
      body: screens[_currentTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Services'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Services
// ═════════════════════════════════════════════════════════════════════
class _ServicesTab extends StatelessWidget {
  const _ServicesTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<StoreService>>(
      stream: firestore.watchServicesForStore(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final services = snapshot.data ?? [];

        if (services.isEmpty) {
          return EmptyState(
            icon: Icons.store,
            title: 'No Services Yet',
            subtitle:
                'Add grooming, boarding, or supply services for pet owners',
            actionText: 'Add Service',
            onAction: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddServiceScreen())),
          );
        }

        return Column(
          children: [
            SectionHeader(
              title: 'My Services (${services.length})',
              actionText: '+ Add',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddServiceScreen()),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return _ServiceCard(service: service);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});
  final StoreService service;

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'grooming':
        return Icons.content_cut;
      case 'boarding':
        return Icons.hotel;
      case 'supplies':
        return Icons.shopping_bag;
      case 'training':
        return Icons.school;
      case 'veterinary':
        return Icons.local_hospital;
      default:
        return Icons.store;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryDark.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconForCategory(service.category),
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.category,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.primaryDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '\$${service.price.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Stats
// ═════════════════════════════════════════════════════════════════════
class _StatsTab extends StatelessWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<StoreService>>(
      stream: firestore.watchServicesForStore(userId),
      builder: (context, snapshot) {
        final services = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 8),
            Text(
              'Store Overview',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                StatCard(
                  icon: Icons.store,
                  label: 'Total Services',
                  value: '${services.length}',
                  color: AppTheme.primaryDark,
                ),
                StatCard(
                  icon: Icons.attach_money,
                  label: 'Avg. Price',
                  value: services.isEmpty
                      ? '\$0'
                      : '\$${(services.fold<double>(0, (sum, s) => sum + s.price) / services.length).toStringAsFixed(0)}',
                  color: AppTheme.primaryDark,
                ),
                StatCard(
                  icon: Icons.category,
                  label: 'Categories',
                  value: '${services.map((s) => s.category).toSet().length}',
                  color: AppTheme.primaryDark,
                ),
                StatCard(
                  icon: Icons.star,
                  label: 'Premium',
                  value: '${services.where((s) => s.price > 50).length}',
                  color: AppTheme.primaryDark,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Category breakdown
            if (services.isNotEmpty) ...[
              Text(
                'By Category',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ..._categoryBreakdown(services).entries.map(
                (entry) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryDark.withValues(
                        alpha: 0.1,
                      ),
                      child: Text(
                        '${entry.value}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    title: Text(
                      entry.key,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Map<String, int> _categoryBreakdown(List<StoreService> services) {
    final map = <String, int>{};
    for (final s in services) {
      map[s.category] = (map[s.category] ?? 0) + 1;
    }
    return map;
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Profile
// ═════════════════════════════════════════════════════════════════════
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();

    return FutureBuilder<Map<String, dynamic>?>(
      future: auth.getUserProfile(),
      builder: (context, snapshot) {
        final profile = snapshot.data;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppTheme.primaryDark,
                child: Icon(Icons.store, size: 40, color: AppTheme.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              profile?['name'] ?? 'Pet Store',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              auth.currentUser?.email ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primaryDark.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Pet Store Owner',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 32),

            _profileTile(
              Icons.person_outline,
              'Store Name',
              profile?['name'] ?? '-',
            ),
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

            const SizedBox(height: 32),

            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
              icon: const Icon(Icons.lock_reset_outlined),
              label: const Text('Change password'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ContactScreen())),
              icon: const Icon(Icons.support_agent_outlined),
              label: const Text('Contact PawfectCare'),
            ),

            OutlinedButton.icon(
              onPressed: () => auth.signOut(),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: Text(
                'Sign Out',
                style: GoogleFonts.poppins(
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
        leading: Icon(icon, color: AppTheme.primaryDark),
        title: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
