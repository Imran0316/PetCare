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
import 'manage_products_screen.dart';
import '../shared/change_password_screen.dart';
import '../shared/contact_screen.dart';
import '../shelter/donation_appeals_screen.dart';
import '../shared/pet_ai_chat_screen.dart';
import '../../widgets/floating_chat_button.dart';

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
      const _ProductsTab(),
      const _OrdersTab(),
      const _BookingsTab(),
      const _StatsTab(),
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
          screens[_currentTab],
          const FloatingChatButton(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF0F3320),
        selectedItemColor: AppTheme.primaryLight,
        unselectedItemColor: Colors.white.withValues(alpha: 0.5),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Services'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Products'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Bookings'),
          BottomNavigationBarItem(
              icon: Icon(Icons.analytics), label: 'Stats'),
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
                color: AppTheme.primaryLight.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconForCategory(service.category),
                color: AppTheme.primaryLight,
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
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.category,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppTheme.primaryLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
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
                color: AppTheme.primaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Products
// ═════════════════════════════════════════════════════════════════════
class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant;
      case 'grooming': return Icons.content_cut;
      case 'toys': return Icons.sports_esports;
      case 'health': return Icons.health_and_safety;
      case 'accessories': return Icons.watch;
      default: return Icons.shopping_bag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    return StreamBuilder<List<Product>>(
      stream: FirestoreService().watchProductsForStore(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final products = snapshot.data ?? [];
        return Column(
          children: [
            SectionHeader(
              title: 'Products (${products.length})',
              actionText: '+ Add',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ManageProductsScreen(),
                ),
              ),
            ),
            if (products.isEmpty)
              const EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'No products yet',
                subtitle: 'Add pet supplies, toys, food, or health products',
                actionText: 'Add Product',
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryLight.withValues(alpha: 0.15),
                          child: Icon(
                            _iconForCategory(product.category),
                            color: AppTheme.primaryLight,
                          ),
                        ),
                        title: Text(
                          product.name,
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)} · ${product.category} · Stock: ${product.stock}',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                        ),
                        trailing: Icon(
                          product.isAvailable ? Icons.check_circle : Icons.cancel,
                          color: product.isAvailable ? AppTheme.primaryLight : Colors.red,
                          size: 20,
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

// ═════════════════════════════════════════════════════════════════════
// TAB: Orders
// ═════════════════════════════════════════════════════════════════════
class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<ProductPurchase>>(
      stream: firestore.watchPurchasesForStore(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            subtitle: 'Product orders will appear here',
          );
        }
        orders.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
        return Column(
          children: [
            SectionHeader(title: 'Orders (${orders.length})'),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final statusColor = order.status == 'confirmed'
                      ? AppTheme.primaryLight
                      : order.status == 'cancelled'
                          ? Colors.red
                          : Colors.orange;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: statusColor.withValues(alpha: 0.15),
                        child: Icon(Icons.shopping_bag, color: statusColor),
                      ),
                      title: Text(
                        '${order.productName} (x${order.quantity})',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        'By: ${order.buyerName} · \$${(order.productPrice * order.quantity).toStringAsFixed(2)}\nStatus: ${order.status}',
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                      ),
                      isThreeLine: true,
                      trailing: order.status == 'pending'
                          ? PopupMenuButton<String>(
                              onSelected: (status) async {
                                await firestore.updateProductPurchaseStatus(
                                  order.purchaseId,
                                  status,
                                );
                                await firestore.addNotification(
                                  userId: order.buyerId,
                                  sourceId: userId,
                                  title: 'Order $status',
                                  body: 'Your order for ${order.productName} has been $status.',
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Order $status.')),
                                  );
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'confirmed', child: Text('Confirm')),
                                PopupMenuItem(value: 'cancelled', child: Text('Decline')),
                              ],
                            )
                          : Text(
                              order.status,
                              style: AppTheme.sora(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: statusColor,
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
}

// ═════════════════════════════════════════════════════════════════════
// TAB: Bookings
// ═════════════════════════════════════════════════════════════════════
class _BookingsTab extends StatelessWidget {
  const _BookingsTab();

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return StreamBuilder<List<ServiceBooking>>(
      stream: firestore.watchBookingsForStore(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final bookings = snapshot.data ?? [];

        if (bookings.isEmpty) {
          return const EmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'No Bookings Yet',
            subtitle:
                'When pet owners book your services, they will appear here',
          );
        }

        // Sort by date descending
        bookings.sort((a, b) => b.preferredDate.compareTo(a.preferredDate));

        return Column(
          children: [
            SectionHeader(
              title: 'Bookings (${bookings.length})',
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final booking = bookings[index];
                  return _BookingCard(
                    booking: booking,
                    firestore: firestore,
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

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.firestore});
  final ServiceBooking booking;
  final FirestoreService firestore;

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

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.pets,
                    color: AppTheme.primaryLight,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.petName,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.white,
                        ),
                      ),
                      Text(
                        booking.serviceName,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppTheme.primaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(booking.status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    booking.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(booking.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 16, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  '${booking.preferredDate.day}/${booking.preferredDate.month}/${booking.preferredDate.year}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.attach_money,
                    size: 16, color: Colors.white70),
                Text(
                  '\$${booking.servicePrice.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryLight,
                  ),
                ),
              ],
            ),
            if (booking.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                booking.notes,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white70,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (booking.status.toLowerCase() == 'pending') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await firestore.updateBookingStatus(
                          booking.bookingId,
                          'cancelled',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Booking declined.')),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        foregroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await firestore.updateBookingStatus(
                          booking.bookingId,
                          'confirmed',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Booking confirmed! ✅')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Confirm'),
                    ),
                  ),
                ],
              ),
            ],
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
                  color: AppTheme.primaryLight,
                ),
                StatCard(
                  icon: Icons.attach_money,
                  label: 'Avg. Price',
                  value: services.isEmpty
                      ? '\$0'
                      : '\$${(services.fold<double>(0, (sum, s) => sum + s.price) / services.length).toStringAsFixed(0)}',
                  color: AppTheme.primaryLight,
                ),
                StatCard(
                  icon: Icons.category,
                  label: 'Categories',
                  value:
                      '${services.map((s) => s.category).toSet().length}',
                  color: AppTheme.primaryLight,
                ),
                StatCard(
                  icon: Icons.star,
                  label: 'Premium',
                  value: '${services.where((s) => s.price > 50).length}',
                  color: AppTheme.primaryLight,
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
                      backgroundColor:
                          AppTheme.primaryLight.withValues(alpha: 0.15),
                      child: Text(
                        '${entry.value}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryLight,
                        ),
                      ),
                    ),
                    title: Text(
                      entry.key,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        color: AppTheme.white,
                      ),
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
                child:
                    Icon(Icons.store, size: 40, color: AppTheme.white),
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
                'Pet Store Owner',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryLight,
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
        leading: Icon(icon, color: AppTheme.primaryLight),
        title: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
        ),
        subtitle: Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppTheme.white,
          ),
        ),
      ),
    );
  }
}
