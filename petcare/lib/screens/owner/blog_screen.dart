import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final _search = TextEditingController();
  String _tag = 'All';
  final _articles = const [
    (
      'Training',
      'A calmer first week with your new pet',
      'Start with short routines, gentle rewards, and one quiet place to rest.',
    ),
    (
      'Nutrition',
      'Simple habits for healthier meals',
      'Fresh water, consistent portions, and a vet-approved diet build lasting health.',
    ),
    (
      'First aid',
      'What belongs in a pet first-aid kit',
      'Keep gauze, tweezers, a digital thermometer, and your clinic number nearby.',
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
      final matchesTag = _tag == 'All' || article.$1 == _tag;
      final matchesSearch =
          query.isEmpty || article.$2.toLowerCase().contains(query);
      return matchesTag && matchesSearch;
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pet care blog')),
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
          ...articles.map(
            (article) => Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const Icon(
                  Icons.article_outlined,
                  color: AppTheme.primaryDark,
                ),
                title: Text(
                  article.$2,
                  style: AppTheme.sora(fontWeight: FontWeight.w600),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${article.$1}\n${article.$3}'),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.bookmark_border),
              ),
            ),
          ),
          if (articles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: Text('No articles match your search.')),
            ),
        ],
      ),
    );
  }
}
