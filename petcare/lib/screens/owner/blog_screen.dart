import 'package:flutter/material.dart';

import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import 'blog_detail_screen.dart';
import 'bookmarks_screen.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final _search = TextEditingController();
  String _tag = 'All';
  final _articles = const [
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
          'Good nutrition is less about chasing trends and more about choosing a consistent, complete diet that matches your pet’s age, size, activity, and medical needs.',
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

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    final articles = _articles.where((article) {
      final matchesTag = _tag == 'All' || article.category == _tag;
      final matchesSearch =
          query.isEmpty ||
          article.title.toLowerCase().contains(query) ||
          article.intro.toLowerCase().contains(query);
      return matchesTag && matchesSearch;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet care blog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Saved articles',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BookmarksScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Search articles',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['All', 'Training', 'Nutrition', 'First aid'].map((tag) {
              return ChoiceChip(
                label: Text(tag),
                selected: _tag == tag,
                onSelected: (_) => setState(() => _tag = tag),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Built-in articles
          if (articles.isNotEmpty) ...[
            Text(
              'Featured Articles',
              style: AppTheme.sora(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...articles.map(
              (article) => Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BlogDetailScreen(article: article),
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(
                    Icons.article_outlined,
                    color: AppTheme.primaryDark,
                  ),
                  title: Text(
                    article.title,
                    style: AppTheme.sora(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('${article.category}\n${article.intro}'),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              ),
            ),
          ],
          // Firestore-backed articles
          StreamBuilder<List<BlogArticle>>(
            stream: FirestoreService().watchPublishedArticles(),
            builder: (context, snapshot) {
              final firestoreArticles = (snapshot.data ?? []).where((a) {
                final matchesTag = _tag == 'All' || a.category == _tag;
                final matchesSearch = query.isEmpty ||
                    a.title.toLowerCase().contains(query) ||
                    a.intro.toLowerCase().contains(query);
                return matchesTag && matchesSearch;
              }).toList();
              if (firestoreArticles.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Community Articles',
                    style: AppTheme.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...firestoreArticles.map(
                    (article) => Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () {
                          // Convert BlogArticle to PetArticle for detail screen
                          final petArticle = PetArticle(
                            category: article.category,
                            title: article.title,
                            intro: article.intro,
                            sections: article.sections
                                .map((s) => (s['heading'] ?? '', s['body'] ?? ''))
                                .toList(),
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BlogDetailScreen(article: petArticle),
                            ),
                          );
                        },
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryLight.withValues(alpha: 0.15),
                          child: const Icon(
                            Icons.edit_note,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                        title: Text(
                          article.title,
                          style: AppTheme.sora(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('${article.category}\n${article.intro}'),
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (articles.isEmpty)
            StreamBuilder<List<BlogArticle>>(
              stream: FirestoreService().watchPublishedArticles(),
              builder: (context, snapshot) {
                final hasFirestore = (snapshot.data ?? []).isNotEmpty;
                if (hasFirestore) return const SizedBox.shrink();
                return const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: Text('No articles match your search.')),
                );
              },
            ),
        ],
      ),
    );
  }
}
