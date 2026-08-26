import 'package:flutter/material.dart';
import '../../models/pawfectcare_models.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _search = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Pet store')),
      body: StreamBuilder<List<StoreService>>(
        stream: FirestoreService().watchAllStoreServices(),
        builder: (context, snapshot) {
          final services = (snapshot.data ?? []).where((service) {
            return (_category == 'All' || service.category == _category) &&
                (query.isEmpty || service.name.toLowerCase().contains(query));
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Search products',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['All', 'Food', 'Grooming', 'Toys', 'Health']
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _category = value ?? 'All'),
              ),
              const SizedBox(height: 12),
              if (services.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: Text('No products found yet.')),
                )
              else
                ...services.map(
                  (service) => Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppTheme.softGreen,
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      title: Text(service.name),
                      subtitle: Text(
                        '${service.category}\n${service.description}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        '\$${service.price.toStringAsFixed(2)}',
                        style: AppTheme.sora(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
