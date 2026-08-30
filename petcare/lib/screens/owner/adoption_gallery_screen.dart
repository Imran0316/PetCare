import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../services/image_upload_service.dart';
import 'adoption_requests_history_screen.dart';

class AdoptionGalleryScreen extends StatelessWidget {
  const AdoptionGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adoption Gallery'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdoptionRequestsHistoryScreen(),
              ),
            ),
            child: const Text('My Requests'),
          ),
        ],
      ),
      body: StreamBuilder<List<ShelterListing>>(
        stream: FirestoreService().watchAllAvailableListings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final listings = snapshot.data ?? [];
          if (listings.isEmpty) {
            return const Center(
              child: Text('No pets are available for adoption yet.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 28),
            itemCount: listings.length,
            itemBuilder: (context, index) =>
                _AdoptionCard(listing: listings[index]),
          );
        },
      ),
    );
  }
}

class _AdoptionCard extends StatelessWidget {
  const _AdoptionCard({required this.listing});
  final ShelterListing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _ListingImage(url: listing.photoUrl),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.type,
                    style: AppTheme.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (listing.gender.isNotEmpty || listing.age > 0)
                    Text(
                      [if (listing.gender.isNotEmpty) listing.gender, if (listing.age > 0) '${listing.age} yrs'].join(' · '),
                      style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                    ),
                  if (listing.healthStatus.isNotEmpty)
                    Text(
                      listing.healthStatus,
                      style: AppTheme.sora(fontSize: 11, color: AppTheme.primaryLight),
                    ),
                  if (listing.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      listing.description,
                      style: AppTheme.sora(fontSize: 11, color: Colors.white70),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    'Looking for a forever home',
                    style: AppTheme.sora(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => _requestAdoption(context),
                    icon: const Icon(Icons.favorite_border, size: 17),
                    label: const Text('Request adoption'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      textStyle: AppTheme.sora(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestAdoption(BuildContext context) async {
    final ownerId = context.read<AuthService>().currentUser?.uid ?? '';
    try {
      await FirestoreService().saveAdoptionRequest(
        AdoptionRequest(
          requestId: '',
          listingId: listing.listingId,
          shelterId: listing.shelterId,
          ownerId: ownerId,
          status: 'pending',
          createdAt: DateTime.now(),
        ),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Adoption request sent successfully.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _ListingImage extends StatelessWidget {
  const _ListingImage({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _ImageFallback();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        ImageUploadService.maybeProxy(url),
        width: 82,
        height: 82,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _ImageFallback(),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) => Container(
    width: 82,
    height: 82,
    decoration: BoxDecoration(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Icon(Icons.pets, color: AppTheme.primaryDark, size: 34),
  );
}
