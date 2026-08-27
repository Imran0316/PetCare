import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class AdoptionRequestsScreen extends StatelessWidget {
  const AdoptionRequestsScreen({super.key, required this.shelterId});
  final String shelterId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adoption Requests')),
      body: StreamBuilder<List<AdoptionRequest>>(
        stream: FirestoreService().watchRequestsForShelter(shelterId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          final requests = snapshot.data ?? [];
          if (requests.isEmpty)
            return const Center(child: Text('No adoption requests yet.'));
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 14),
            children: requests
                .map((request) => _RequestCard(request: request))
                .toList(),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});
  final AdoptionRequest request;

  @override
  Widget build(BuildContext context) {
    final pending = request.status.toLowerCase() == 'pending';
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppTheme.softGreen,
          child: Icon(Icons.favorite_outline, color: AppTheme.primaryDark),
        ),
        title: Text(
          'Pet listing: ${request.listingId}',
          style: AppTheme.sora(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Applicant: ${request.ownerId}\n${request.status}',
          style: AppTheme.sora(fontSize: 12, color: AppTheme.textLight),
        ),
        isThreeLine: true,
        trailing: pending
            ? PopupMenuButton<String>(
                onSelected: (status) => _update(context, status),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'approved', child: Text('Approve')),
                  PopupMenuItem(value: 'rejected', child: Text('Reject')),
                ],
              )
            : Text(
                request.status,
                style: AppTheme.sora(
                  fontSize: 11,
                  color: AppTheme.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Future<void> _update(BuildContext context, String status) async {
    try {
      if (status == 'approved') {
        await FirestoreService().approveAdoptionRequest(request.requestId);
      } else {
        await FirestoreService().updateAdoptionRequest(
          AdoptionRequest(
            requestId: request.requestId,
            listingId: request.listingId,
            shelterId: request.shelterId,
            ownerId: request.ownerId,
            status: status,
            createdAt: request.createdAt,
          ),
        );
        await FirestoreService().addNotification(
          userId: request.ownerId,
          sourceId: request.shelterId,
          title: 'Adoption request rejected',
          body: 'The shelter has reviewed your adoption request.',
        );
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request $status successfully.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    }
  }
}
