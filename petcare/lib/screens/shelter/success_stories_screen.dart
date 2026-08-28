import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../services/image_upload_service.dart';
import 'add_success_story_screen.dart';

class SuccessStoriesScreen extends StatelessWidget {
  const SuccessStoriesScreen({super.key, this.showAddButton = true});

  final bool showAddButton;

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Success Stories'),
        actions: [
          if (showAddButton)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add story',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AddSuccessStoryScreen(),
                ),
              ),
            ),
        ],
      ),
      body: StreamBuilder<List<SuccessStory>>(
        stream: firestore.watchAllSuccessStories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final stories = snapshot.data ?? [];

          if (stories.isEmpty) {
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
                      Icons.pets,
                      size: 56,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No success stories yet',
                    style: AppTheme.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Adoption success stories will appear here\nonce shelters start sharing them.',
                    style: AppTheme.sora(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: stories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final story = stories[index];
              return _StoryCard(story: story);
            },
          );
        },
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});
  final SuccessStory story;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),                    child: Icon(
                    Icons.favorite,
                    color: AppTheme.primaryLight,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${story.petName} found a home! 🏠',
                        style: AppTheme.sora(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (story.adopterName.isNotEmpty)
                        Text(
                          'Adopted by ${story.adopterName}',
                          style: AppTheme.sora(
                            fontSize: 13,
                            color: AppTheme.primaryLight,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (story.photoUrl.isNotEmpty) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  ImageUploadService.maybeProxy(story.photoUrl),
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.pets,
                      size: 48,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                ),
              ),
            ],
            if (story.story.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                story.story,
                style: AppTheme.sora(
                  fontSize: 14,
                  height: 1.6,
                  color: Colors.white,
                ),
              ),
            ],
            if (story.createdAt != null) ...[
              const SizedBox(height: 12),
              Text(
                '${story.createdAt!.day}/${story.createdAt!.month}/${story.createdAt!.year}',
                style: AppTheme.sora(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
