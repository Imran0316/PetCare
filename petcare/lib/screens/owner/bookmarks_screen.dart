import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import 'blog_detail_screen.dart';

/// Hard-coded articles matching the blog screen data.
const _allArticles = [
  PetArticle(
    category: 'Training',
    title: 'A calmer first week with your new pet',
    intro:
        'The first week is about trust, rhythm, and giving your pet a clear place in the household. Small predictable moments build confidence faster than long training sessions.',
    sections: [
      (
        'Start with a safe base',
        'Choose one quiet area with water, bedding, and a few appropriate toys. Let your pet approach the rest of the home at their own pace, especially after travel or a shelter transition.',
      ),
      (
        'Use tiny, repeatable routines',
        'Feed, rest, play, and bathroom breaks at roughly consistent times. Reward the behavior you want immediately with a calm voice, a treat, or a favorite toy.',
      ),
      (
        'Read the signals',
        'Yawning, lip licking, hiding, or turning away can mean your pet needs a break. Pause before excitement becomes fear, and end every session on a manageable success.',
      ),
    ],
  ),
  PetArticle(
    category: 'Nutrition',
    title: 'Simple habits for healthier meals',
    intro:
        'Good nutrition is less about chasing trends and more about choosing a consistent, complete diet that matches your pet\'s age, size, activity, and medical needs.',
    sections: [
      (
        'Keep water available',
        'Refresh clean water regularly and place bowls somewhere your pet can reach without competing with other animals. Increased thirst can be worth discussing with a veterinarian.',
      ),
      (
        'Measure portions',
        'Use the feeding guide as a starting point, then watch body condition and energy. Treats count too, so keep extras modest and avoid sudden diet changes.',
      ),
      (
        'Change foods slowly',
        'When a new diet is needed, transition over several days by mixing increasing amounts of the new food. Stop and contact your vet if vomiting, diarrhea, or refusal to eat continues.',
      ),
    ],
  ),
  PetArticle(
    category: 'First aid',
    title: 'What belongs in a pet first-aid kit',
    intro:
        'A small, labeled kit helps you stay calm during minor injuries while you arrange professional care. It is not a replacement for veterinary treatment.',
    sections: [
      (
        'Useful basics',
        'Pack sterile gauze, self-adhesive bandage wrap, blunt scissors, tweezers, disposable gloves, a digital thermometer, saline, and a towel.',
      ),
      (
        'Know what not to use',
        'Do not give human pain medicine or apply household creams unless a veterinarian tells you to. Some common medicines are dangerous to pets.',
      ),
      (
        'Keep contacts ready',
        'Store your regular clinic, emergency clinic, and poison-control contacts in your phone and inside the kit. Practice transporting your pet safely before an emergency happens.',
      ),
    ],
  ),
];

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  PetArticle? _findArticle(String title) {
    try {
      return _allArticles.firstWhere((a) => a.title == title);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Articles')),
      body: StreamBuilder<List<BlogBookmark>>(
        stream: firestore.watchBookmarksForUser(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookmarks = snapshot.data ?? [];

          if (bookmarks.isEmpty) {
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
                      Icons.bookmark_border,
                      size: 56,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No saved articles',
                    style: AppTheme.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Browse the blog and tap the bookmark icon\nto save articles for later.',
                    style: AppTheme.sora(
                      fontSize: 14,
                      color: AppTheme.textLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bookmarks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final bookmark = bookmarks[index];
              final article = _findArticle(bookmark.articleTitle);

              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.softGreen,
                    child: Icon(
                      Icons.article_outlined,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  title: Text(
                    bookmark.articleTitle,
                    style: AppTheme.sora(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      bookmark.articleCategory,
                      style: AppTheme.sora(
                        fontSize: 12,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.bookmark,
                      color: AppTheme.primaryDark,
                    ),
                    tooltip: 'Remove bookmark',
                    onPressed: () async {
                      await firestore.removeBookmark(bookmark.bookmarkId);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Removed "${bookmark.articleTitle}" from bookmarks',
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  onTap: article != null
                      ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BlogDetailScreen(article: article),
                            ),
                          )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
