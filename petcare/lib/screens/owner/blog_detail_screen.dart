import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class BlogDetailScreen extends StatefulWidget {
  const BlogDetailScreen({super.key, required this.article});
  final PetArticle article;

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.article.category),
      actions: [
        IconButton(
          tooltip: 'Bookmark article',
          icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () => setState(() => _saved = !_saved),
        ),
        IconButton(
          tooltip: 'Share article',
          icon: const Icon(Icons.share_outlined),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Article link ready to share.')),
          ),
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
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  section.$2,
                  style: AppTheme.sora(
                    fontSize: 14,
                    height: 1.6,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.softGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppTheme.primaryDark),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'For urgent symptoms, contact a qualified veterinarian rather than relying on online guidance.',
                  style: AppTheme.sora(fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
