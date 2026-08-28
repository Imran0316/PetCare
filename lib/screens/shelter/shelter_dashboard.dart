import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/pawfectcare_models.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';
import 'add_listing_screen.dart';
import 'adoption_requests_screen.dart';
import 'success_stories_screen.dart';
import '../owner/notification_screen.dart';
import '../shared/change_password_screen.dart';
import '../shared/contact_screen.dart';

class ShelterDashboard extends StatefulWidget {
  const ShelterDashboard({super.key});

  @override
  State<ShelterDashboard> createState() => _ShelterDashboardState();
}

class _ShelterDashboardState extends State<ShelterDashboard> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _OverviewTab(),
      const _MyListingsTab(),
      const _AvailableTab(),
      _RequestsTab(
        shelterId: context.read<AuthService>().currentUser?.uid ?? '',
      ),
      const _ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏠 '),
            Text(
              'PawfectCare Shelter',
              style: AppTheme.sora(fontWeight: FontWeight.bold),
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Listings',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Available',
          ),
          NavigationDestination(
            icon: Icon(Icons.inbox_outlined),
            selectedIcon: Icon(Icons.inbox),
            label: 'Requests',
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

class _RequestsTab extends StatelessWidget {
  const _RequestsTab({required this.shelterId});
  final String shelterId;

  @override
  Widget build(BuildContext context) =>
      AdoptionRequestsScreen(shelterId: shelterId);
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    final shelterId = context.read<AuthService>().currentUser?.uid ?? '';
    return StreamBuilder<List<ShelterListing>>(
      stream: FirestoreService().watchListingsForShelter(shelterId),
      builder: (context, snapshot) {
        final listings = snapshot.data ?? [];
        final available = listings
            .where((listing) => !listing.isAdopted)
            .length;
        final adopted = listings.length - available;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Text(
              'Welcome back,',
              style: AppTheme.sora(fontSize: 14, color: AppTheme.textLight),
            ),
            const SizedBox(height: 3),
            Text(
              'Pet shelter',
              style: AppTheme.sora(fontSize: 27, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            _ShelterBanner(
              onAddListing: () => _openAddListing(context),
              count: available,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    icon: Icons.home_work_outlined,
                    value: '${listings.length}',
                    label: 'Total listings',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    icon: Icons.favorite_outline,
                    value: '$adopted',
                    label: 'Adopted',
                    color: const Color(0xFF3676B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Recently listed',
              style: AppTheme.sora(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (listings.isEmpty)
              _EmptyListingCard(onAddListing: () => _openAddListing(context))
            else
              ...listings
                  .take(3)
                  .map((listing) => _ListingCard(listing: listing)),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SuccessStoriesScreen()),
              ),
              icon: const Icon(Icons.celebration_outlined),
              label: const Text('View success stories'),
            ),
          ],
        );
      },
    );
  }

  void _openAddListing(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const AddListingScreen()));
}

class _ShelterBanner extends StatelessWidget {
  const _ShelterBanner({required this.onAddListing, required this.count});
  final VoidCallback onAddListing;
  final int count;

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
                'Help every pet\nfind their home.',
                style: AppTheme.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$count pets currently looking for a family',
                style: AppTheme.sora(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
              const SizedBox(height: 15),
              TextButton.icon(
                onPressed: onAddListing,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Add listing'),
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
          Icons.home_work_outlined,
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
    this.color = AppTheme.primaryDark,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.darkGreenBg,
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
              style: AppTheme.sora(
                fontSize: 11,
                color: AppTheme.primaryLight.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _EmptyListingCard extends StatelessWidget {
  const _EmptyListingCard({required this.onAddListing});
  final VoidCallback onAddListing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.darkGreenBg,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppTheme.primaryLight.withValues(alpha: 0.15),
      ),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.home_outlined,
          color: AppTheme.primaryLight,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Start by adding a pet looking for a home.',
            style: AppTheme.sora(
              fontSize: 13,
              color: AppTheme.primaryLight.withValues(alpha: 0.7),
            ),
          ),
        ),
        TextButton(onPressed: onAddListing, child: const Text('Add')),
      ],
    ),
  );
}

// ═════════════════════════════════════════════════════════════════════
// TAB: My Listings
// ═════════════════════════════════════════════════════════════════════
class _MyListingsTab extends StatelessWidget {
  const _MyListingsTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<ShelterListing>>(
      stream: firestore.watchListingsForShelter(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final listings = snapshot.data ?? [];

        if (listings.isEmpty) {
          return EmptyState(
            icon: Icons.home_outlined,
            title: 'No Listings Yet',
            subtitle: 'Add a pet that\'s looking for a forever home',
            actionText: 'Add Listing',
            onAction: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddListingScreen())),
          );
        }

        return Column(
          children: [
            SectionHeader(
              title: 'My Listings (${listings.length})',
              actionText: '+ Add',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddListingScreen()),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: listings.length,
                itemBuilder: (context, index) {
                  final listing = listings[index];
                  return _ListingCard(listing: listing);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing});
  final ShelterListing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: listing.isAdopted
                    ? Colors.grey.withValues(alpha: 0.2)
                    : AppTheme.primaryLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.pets,
                color: listing.isAdopted ? Colors.grey : AppTheme.primaryDark,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.type,
                    style: AppTheme.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (listing.gender.isNotEmpty || listing.age > 0)
                    Text(
                      [if (listing.gender.isNotEmpty) listing.gender, if (listing.age > 0) '${listing.age} yrs'].join(' · '),
                      style: AppTheme.sora(fontSize: 12, color: AppTheme.textLight),
                    ),
                  if (listing.healthStatus.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      listing.healthStatus,
                      style: AppTheme.sora(fontSize: 11, color: AppTheme.primaryDark),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: listing.isAdopted
                          ? Colors.grey.withValues(alpha: 0.15)
                          : AppTheme.primaryDark.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      listing.isAdopted ? 'Adopted ✅' : 'Available 💚',
                      style: AppTheme.sora(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: listing.isAdopted
                            ? Colors.grey.shade600
                            : AppTheme.primaryDark,
                      ),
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
                      builder: (_) =>
                          AddListingScreen(existingListing: listing),
                    ),
                  );
                } else if (action == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete listing?'),
                      content: Text(
                        'This will permanently remove the listing for "${listing.type}".',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    await FirestoreService().deleteShelterListing(
                      listing.listingId,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Listing deleted.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Available Pets (from all shelters)
// ═════════════════════════════════════════════════════════════════════
class _AvailableTab extends StatelessWidget {
  const _AvailableTab();

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return StreamBuilder<List<ShelterListing>>(
      stream: firestore.watchAllAvailableListings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final listings = snapshot.data ?? [];

        if (listings.isEmpty) {
          return const EmptyState(
            icon: Icons.pets,
            title: 'No Pets Available',
            subtitle: 'Check back soon for new pets looking for a home!',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: listings.length,
          itemBuilder: (context, index) {
            final listing = listings[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    PetAvatar(species: listing.type, radius: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            listing.type,
                            style: AppTheme.sora(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (listing.gender.isNotEmpty || listing.age > 0)
                            Text(
                              [if (listing.gender.isNotEmpty) listing.gender, if (listing.age > 0) '${listing.age} yrs'].join(' · '),
                              style: AppTheme.sora(
                                fontSize: 12,
                                color: AppTheme.textLight,
                              ),
                            ),
                          if (listing.healthStatus.isNotEmpty)
                            Text(
                              listing.healthStatus,
                              style: AppTheme.sora(
                                fontSize: 12,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            'Looking for a forever home 💚',
                            style: AppTheme.sora(
                              fontSize: 13,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final requesterId =
                            context.read<AuthService>().currentUser?.uid ?? '';
                        try {
                          await firestore.saveAdoptionRequest(
                            AdoptionRequest(
                              requestId: '',
                              listingId: listing.listingId,
                              shelterId: listing.shelterId,
                              ownerId: requesterId,
                              status: 'pending',
                              createdAt: DateTime.now(),
                            ),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Adoption request for ${listing.type} sent! 💚',
                                ),
                                backgroundColor: AppTheme.primaryDark,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          }
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.toString())),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: AppTheme.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Adopt',
                        style: AppTheme.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
                child: Icon(Icons.home, size: 40, color: AppTheme.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              profile?['name'] ?? 'Pet Shelter',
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
                'Pet Shelter',
                style: AppTheme.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 32),

            _profileTile(
              Icons.home_outlined,
              'Shelter Name',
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
        leading: Icon(icon, color: AppTheme.primaryDark),
        title: Text(
          label,
          style: AppTheme.sora(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: AppTheme.sora(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
