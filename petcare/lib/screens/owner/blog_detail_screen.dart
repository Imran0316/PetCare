import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class BlogDetailScreen extends StatefulWidget {
  const BlogDetailScreen({super.key, required this.article});
  final PetArticle article;

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article.category),
        actions: [
          // Persistent bookmark toggle
          StreamBuilder<bool>(
            stream: firestore.isArticleBookmarked(userId, widget.article.title),
            builder: (context, snapshot) {
              final isBookmarked = snapshot.data ?? false;
              return IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark article',
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? AppTheme.primaryLight : null,
                ),
                onPressed: () async {
                  if (isBookmarked) {
                    // Find and remove
                    final bookmarks = await firestore
                        .watchBookmarksForUser(userId)
                        .first;
                    final bookmark = bookmarks.firstWhere(
                      (b) => b.articleTitle == widget.article.title,
                      orElse: () => BlogBookmark(
                        bookmarkId: '',
                        userId: userId,
                        articleTitle: widget.article.title,
                        articleCategory: widget.article.category,
                      ),
                    );
                    if (bookmark.bookmarkId.isNotEmpty) {
                      await firestore.removeBookmark(bookmark.bookmarkId);
                    }
                  } else {
                    await firestore.addBookmark(
                      BlogBookmark(
                        bookmarkId: '',
                        userId: userId,
                        articleTitle: widget.article.title,
                        articleCategory: widget.article.category,
                      ),
                    );
                  }
                },
              );
            },
          ),
          IconButton(
            tooltip: 'Share article',
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              Share.share(
                '${widget.article.title}\n\n${widget.article.intro}\n\nRead more on PawfectCare',
                subject: widget.article.title,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.primaryDark,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.article.category.toUpperCase(),
                  style: AppTheme.sora(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.article.title,
                  style: AppTheme.sora(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'PawfectCare editorial | 6 min read',
                  style: AppTheme.sora(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            widget.article.intro,
            style: AppTheme.sora(
              fontSize: 16,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 22),
          ...widget.article.sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: AppTheme.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    section.$2,
                    style: AppTheme.sora(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.primaryLight),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'For urgent symptoms, contact a qualified veterinarian rather than relying on online guidance.',
                    style: AppTheme.sora(fontSize: 12, height: 1.4, color: Colors.white70),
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

class PetArticle {
  const PetArticle({
    required this.category,
    required this.title,
    required this.intro,
    required this.sections,
  });
  final String category;
  final String title;
  final String intro;
  final List<(String, String)> sections;
}
