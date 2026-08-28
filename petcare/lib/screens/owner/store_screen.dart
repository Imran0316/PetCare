import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../services/image_upload_service.dart';
import 'product_detail_screen.dart';
import 'wishlist_screen.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _search = TextEditingController();
  String _category = 'All';
  String _sortBy = 'name';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<StoreService> _sortServices(List<StoreService> services) {
    final sorted = List<StoreService>.from(services);
    switch (_sortBy) {
      case 'price_low':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'popularity':
        sorted.sort((a, b) => b.clickCount.compareTo(a.clickCount));
        break;
      case 'name':
      default:
        sorted.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    final isWide = MediaQuery.sizeOf(context).width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_outline),
            tooltip: 'Wishlist',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const WishlistScreen())),
          ),
        ],
      ),
      body: StreamBuilder<List<StoreService>>(
        stream: FirestoreService().watchAllStoreServices(),
        builder: (context, snapshot) {
          var services = (snapshot.data ?? []).where((service) {
            return (_category == 'All' || service.category == _category) &&
                (query.isEmpty ||
                    service.name.toLowerCase().contains(query) ||
                    service.description.toLowerCase().contains(query));
          }).toList();
          services = _sortServices(services);

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: AppTheme.sora(fontSize: 15, color: AppTheme.white),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryLight),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.primaryLight),
                            onPressed: () {
                              _search.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ),
              // Category chips - horizontal scrollable
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: ['All', 'Food', 'Grooming', 'Toys', 'Health'].map((cat) {
                    final isSelected = _category == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _category = cat),
                        selectedColor: AppTheme.primaryLight,
                        checkmarkColor: AppTheme.primaryDark,
                        backgroundColor: AppTheme.darkGreenBg,
                        labelStyle: AppTheme.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? AppTheme.primaryDark : AppTheme.primaryLight.withValues(alpha: 0.7),
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight.withValues(alpha: 0.2),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              // Sort row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      '${services.length} products',
                      style: AppTheme.sora(fontSize: 13, color: Colors.white70),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      onSelected: (value) => setState(() => _sortBy = value),
                      icon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sort, size: 18, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            _sortLabel,
                            style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'name', child: Text('Sort by Name')),
                        const PopupMenuItem(value: 'price_low', child: Text('Price: Low → High')),
                        const PopupMenuItem(value: 'price_high', child: Text('Price: High → Low')),
                        const PopupMenuItem(value: 'popularity', child: Text('Most Popular')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Products grid/list
              Expanded(
                child: services.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shopping_bag_outlined, size: 56, color: Colors.white38),
                            const SizedBox(height: 16),
                            Text(
                              'No products found',
                              style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Products from pet stores will appear here.',
                              style: AppTheme.sora(fontSize: 13, color: Colors.white70),
                            ),
                          ],
                        ),
                      )
                    : isWide
                        ? GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.6,
                            ),
                            itemCount: services.length,
                            itemBuilder: (context, index) => _ProductCard(
                              service: services[index],
                              onBook: (s) => _showBookingDialog(context, s),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: services.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) => _ProductCard(
                              service: services[index],
                              onBook: (s) => _showBookingDialog(context, s),
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  String get _sortLabel {
    switch (_sortBy) {
      case 'price_low': return 'Price ↑';
      case 'price_high': return 'Price ↓';
      case 'popularity': return 'Popular';
      default: return 'Name';
    }
  }

  void _showBookingDialog(BuildContext context, StoreService service) {
    final noteController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    Pet? selectedPet;
    bool isLoading = false;
    final userId = context.read<AuthService>().currentUser?.uid ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Book: ${service.name}',
                  style: AppTheme.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${service.price.toStringAsFixed(2)} · ${service.category}',
                  style: AppTheme.sora(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),

                // Pet selector
                Text(
                  'Select your pet',
                  style: AppTheme.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<List<Pet>>(
                  stream: FirestoreService().watchPetsForUser(userId),
                  builder: (context, petSnapshot) {
                    final pets = petSnapshot.data ?? [];
                    if (pets.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryLight.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'No pets added yet. Add a pet first to book services.',
                  style: AppTheme.sora(
                    fontSize: 13,
                    color: Colors.white70,
                          ),
                        ),
                      );
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pets.map((pet) {
                        final isSelected = selectedPet?.petId == pet.petId;
                        return GestureDetector(
                          onTap: () => setSheetState(() => selectedPet = pet),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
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
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _emojiForSpecies(pet.species),
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  pet.name,
                                  style: AppTheme.sora(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? AppTheme.primaryDark
                                        : AppTheme.primaryLight,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.check,
                                    color: AppTheme.primaryDark,
                                    size: 16,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Date picker
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today, color: AppTheme.primaryLight),
                  title: Text(
                    'Preferred date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: AppTheme.sora(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) setSheetState(() => selectedDate = picked);
                  },
                ),
                const SizedBox(height: 12),

                // Notes
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Any special requests for your pet?',
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 20),

                // Confirm button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (selectedPet == null) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select a pet.'),
                                ),
                              );
                              return;
                            }
                            setSheetState(() => isLoading = true);
                            final firestore = FirestoreService();
                            await firestore.trackServiceClick(service.serviceId);
                            await firestore.saveServiceBooking(
                              ServiceBooking(
                                bookingId: '',
                                serviceId: service.serviceId,
                                serviceName: service.name,
                                serviceCategory: service.category,
                                servicePrice: service.price,
                                storeOwnerId: service.storeOwnerId,
                                ownerId: userId,
                                petId: selectedPet!.petId,
                                petName: selectedPet!.name,
                                preferredDate: selectedDate,
                                notes: noteController.text.trim(),
                              ),
                            );
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Booking sent for ${selectedPet!.name}! 🎉',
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
                      disabledBackgroundColor: AppTheme.primaryDark.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppTheme.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'Confirm Booking',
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

  String _emojiForSpecies(String species) {
    switch (species.toLowerCase()) {
      case 'dog': return '🐶';
      case 'cat': return '🐱';
      case 'bird': return '🐦';
      case 'fish': return '🐠';
      case 'rabbit': return '🐰';
      case 'hamster': return '🐹';
      case 'turtle': return '🐢';
      case 'snake': return '🐍';
      default: return '🐾';
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.service, required this.onBook});
  final StoreService service;
  final ValueChanged<StoreService> onBook;

  void _openDetail(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return GestureDetector(
      onTap: () => _openDetail(context),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image or icon
          Container(
            height: 100,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppTheme.cardDark,
            ),
            child: service.imageUrl.isNotEmpty
                ? Image.network(
                    ImageUploadService.maybeProxy(service.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _PlaceholderIcon(category: service.category),
                  )
                : _PlaceholderIcon(category: service.category),
          ),
          // Product info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        service.name,
                        style: AppTheme.sora(fontSize: 15, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StreamBuilder<bool>(
                      stream: firestore.isServiceWishlisted(userId, service.serviceId),
                      builder: (context, snapshot) {
                        final isWishlisted = snapshot.data ?? false;
                        return GestureDetector(
                          onTap: () async {
                            if (isWishlisted) {
                              final items = await firestore.watchWishlistForUser(userId).first;
                              final item = items.firstWhere(
                                (i) => i.serviceId == service.serviceId,
                                orElse: () => WishlistItem(
                                  wishlistId: '', userId: userId,
                                  serviceId: service.serviceId,
                                  serviceName: service.name,
                                  serviceCategory: service.category,
                                  servicePrice: service.price,
                                ),
                              );
                              if (item.wishlistId.isNotEmpty) {
                                await firestore.removeFromWishlist(item.wishlistId);
                              }
                            } else {
                              await firestore.addToWishlist(WishlistItem(
                                wishlistId: '', userId: userId,
                                serviceId: service.serviceId,
                                serviceName: service.name,
                                serviceCategory: service.category,
                                servicePrice: service.price,
                                serviceDescription: service.description,
                              ));
                            }
                          },
                          child: Icon(
                            isWishlisted ? Icons.favorite : Icons.favorite_outline,
                            color: isWishlisted ? Colors.red : Colors.white70,
                            size: 20,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  service.category,
                  style: AppTheme.sora(fontSize: 11, color: AppTheme.primaryLight, fontWeight: FontWeight.w500),
                ),
                if (service.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    service.description,
                    style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${service.price.toStringAsFixed(2)}',
                      style: AppTheme.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryLight,
                      ),
                    ),
                    const Spacer(),
                    if (service.clickCount > 0)
                      Text(
                        '${service.clickCount} views',
                        style: AppTheme.sora(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                // Book / Visit buttons
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          onPressed: () => onBook(service),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryDark,
                            foregroundColor: AppTheme.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Book Service',
                            style: AppTheme.sora(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (service.externalUrl.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 36,
                        width: 36,
                        child: OutlinedButton(
                          onPressed: () async {
                            await firestore.trackServiceClick(service.serviceId);
                            final uri = Uri.parse(service.externalUrl);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Icon(Icons.open_in_new, size: 16),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (category.toLowerCase()) {
      case 'grooming': icon = Icons.content_cut; break;
      case 'food': icon = Icons.restaurant; break;
      case 'toys': icon = Icons.sports_esports; break;
      case 'health': icon = Icons.health_and_safety; break;
      default: icon = Icons.store;
    }
    return Center(
      child: Icon(icon, size: 40, color: AppTheme.primaryDark.withValues(alpha: 0.4)),
    );
  }
}
