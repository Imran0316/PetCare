import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class BlogManagementScreen extends StatelessWidget {
  const BlogManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New article',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BlogEditorScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<BlogArticle>>(
        stream: firestore.watchAllBlogArticles(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final articles = snapshot.data ?? [];
          if (articles.isEmpty) {
            return EmptyState(
              icon: Icons.article_outlined,
              title: 'No articles yet',
              subtitle: 'Tap + to write your first article',
              actionText: 'Write Article',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BlogEditorScreen()),
              ),
            );
          }

          // Separate by status
          final published = articles.where((a) => a.status == 'published').toList();
          final drafts = articles.where((a) => a.status == 'draft').toList();
          final archived = articles.where((a) => a.status == 'archived').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (published.isNotEmpty) ...[
                _SectionHeader(title: 'Published (${published.length})'),
                ...published.map((a) => _ArticleCard(article: a)),
                const SizedBox(height: 16),
              ],
              if (drafts.isNotEmpty) ...[
                _SectionHeader(title: 'Drafts (${drafts.length})'),
                ...drafts.map((a) => _ArticleCard(article: a)),
                const SizedBox(height: 16),
              ],
              if (archived.isNotEmpty) ...[
                _SectionHeader(title: 'Archived (${archived.length})'),
                ...archived.map((a) => _ArticleCard(article: a)),
                const SizedBox(height: 16),
              ],
              if (published.isEmpty && drafts.isEmpty && archived.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No articles yet.')),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: AppTheme.sora(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});
  final BlogArticle article;

  Color _statusColor(String status) {
    switch (status) {
      case 'published':
        return AppTheme.primaryLight;
      case 'archived':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        style: AppTheme.sora(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(article.status)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              article.status.toUpperCase(),
                              style: AppTheme.sora(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: _statusColor(article.status),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            article.category,
                            style: AppTheme.sora(
                              fontSize: 12,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    if (action == 'edit') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BlogEditorScreen(existing: article),
                        ),
                      );
                    } else if (action == 'publish') {
                      await firestore.updateBlogArticleStatus(
                        article.articleId,
                        'published',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Article published!')),
                        );
                      }
                    } else if (action == 'archive') {
                      await firestore.updateBlogArticleStatus(
                        article.articleId,
                        'archived',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Article archived.')),
                        );
                      }
                    } else if (action == 'unpublish') {
                      await firestore.updateBlogArticleStatus(
                        article.articleId,
                        'draft',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Article moved to drafts.')),
                        );
                      }
                    } else if (action == 'delete') {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete article?'),
                          content: const Text(
                            'This will permanently delete the article.',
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
                      if (confirmed == true) {
                        await firestore.deleteBlogArticle(article.articleId);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Article deleted.')),
                          );
                        }
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    if (article.status != 'published')
                      const PopupMenuItem(
                        value: 'publish',
                        child: Text('Publish'),
                      ),
                    if (article.status == 'published')
                      const PopupMenuItem(
                        value: 'unpublish',
                        child: Text('Move to Drafts'),
                      ),
                    if (article.status != 'archived')
                      const PopupMenuItem(
                        value: 'archive',
                        child: Text('Archive'),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
            if (article.intro.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                article.intro,
                style: AppTheme.sora(fontSize: 12, color: Colors.white70),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Blog Editor Screen
// ═══════════════════════════════════════════════════════════════════
class BlogEditorScreen extends StatefulWidget {
  const BlogEditorScreen({super.key, this.existing});
  final BlogArticle? existing;

  @override
  State<BlogEditorScreen> createState() => _BlogEditorScreenState();
}

class _BlogEditorScreenState extends State<BlogEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _introController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final List<Map<String, String>> _sections = [];
  bool _isLoading = false;
  String _status = 'draft';

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _titleController.text = e.title;
      _categoryController.text = e.category;
      _introController.text = e.intro;
      _imageUrlController.text = e.imageUrl;
      _sections.addAll(e.sections);
      _status = e.status;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _introController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _addSection() {
    setState(() {
      _sections.add({'heading': '', 'body': ''});
    });
  }

  void _removeSection(int index) {
    setState(() {
      _sections.removeAt(index);
    });
  }

  Future<void> _save({bool publish = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final userId = context.read<AuthService>().currentUser?.uid ?? '';
    final auth = context.read<AuthService>();
    final role = (await auth.getUserRole())?.name ?? 'petOwner';
    final firestore = FirestoreService();

    final sections = _sections
        .where((s) => (s['heading'] ?? '').trim().isNotEmpty || (s['body'] ?? '').trim().isNotEmpty)
        .map((s) => {
              'heading': (s['heading'] ?? '').trim(),
              'body': (s['body'] ?? '').trim(),
            })
        .toList();

    await firestore.saveBlogArticle(
      BlogArticle(
        articleId: widget.existing?.articleId ?? '',
        authorId: userId,
        authorRole: role,
        title: _titleController.text.trim(),
        category: _categoryController.text.trim(),
        intro: _introController.text.trim(),
        sections: sections,
        imageUrl: _imageUrlController.text.trim(),
        status: publish ? 'published' : _status,
        createdAt: widget.existing?.createdAt,
      ),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          publish ? 'Article published!' : 'Article saved as draft.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Article' : 'New Article'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => _save(publish: false),
            child: const Text('Save Draft'),
          ),
          TextButton(
            onPressed: _isLoading ? null : () => _save(publish: true),
            child: const Text('Publish'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PetCareTextField(
              label: 'Title',
              hint: 'Article title',
              controller: _titleController,
              prefixIcon: Icons.title,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Category',
              hint: 'e.g., Training, Nutrition, Health, First aid',
              controller: _categoryController,
              prefixIcon: Icons.category_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a category' : null,
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Cover Image URL (optional)',
              hint: 'https://...',
              controller: _imageUrlController,
              prefixIcon: Icons.image_outlined,
            ),
            const SizedBox(height: 16),
            PetCareTextField(
              label: 'Introduction',
              hint: 'A brief intro for the article',
              controller: _introController,
              prefixIcon: Icons.short_text,
              maxLines: 3,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Write an introduction' : null,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Sections',
                  style: AppTheme.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Add section',
                  onPressed: _addSection,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_sections.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryLight.withValues(alpha: 0.15),
                  ),
                ),
                child: Text(
                  'Tap + to add sections to your article.',
                  style: AppTheme.sora(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            ...List.generate(_sections.length, (index) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Section ${index + 1}',
                            style: AppTheme.sora(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryLight,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                              size: 20,
                            ),
                            tooltip: 'Remove section',
                            onPressed: () => _removeSection(index),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: _sections[index]['heading'],
                        onChanged: (v) => _sections[index]['heading'] = v,
                        decoration: const InputDecoration(
                          hintText: 'Section heading',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: _sections[index]['body'],
                        onChanged: (v) => _sections[index]['body'] = v,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Section content',
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 32),
            PrimaryButton(
              text: isEditing ? 'Update Article' : 'Save Article',
              isLoading: _isLoading,
              icon: Icons.save_outlined,
              onPressed: () => _save(),
            ),
          ],
        ),
      ),
    );
  }
}
