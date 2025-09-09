import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../services/public_posts_service.dart';
import '../widgets/post_card.dart';
import '../widgets/category_filter.dart';
import 'add_post_screen.dart';
import 'public_posts_screen.dart';
import 'reports_list_screen.dart';
import 'report_write_screen.dart';
import 'first_aid_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirestoreService>().fetchPosts();
      context.read<PublicPostsService>().fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('होम'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<FirestoreService>().fetchPosts();
            },
          ),
        ],
      ),
      body: Consumer<FirestoreService>(
        builder: (context, firestoreService, child) {
          if (firestoreService.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (firestoreService.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    firestoreService.error!,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      firestoreService.clearError();
                      firestoreService.fetchPosts();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final posts = _selectedCategory == 'All'
              ? firestoreService.posts
              : firestoreService.getPostsByCategory(_selectedCategory);

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportWriteScreen()));
                      },
                      icon: const Icon(Icons.report),
                      label: const Text('रिपोर्ट'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsListScreen()));
                      },
                      icon: const Icon(Icons.list_alt),
                      label: const Text('रिपोर्टहरू'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FirstAidScreen()));
                },
                icon: const Icon(Icons.health_and_safety),
                label: const Text('प्राथमिक उपचार'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('सार्वजनिक पोस्ट', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              _PublicPostsPreview(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PublicPostsScreen()));
        },
        icon: const Icon(Icons.forum),
        label: const Text('सार्वजनिक पोस्ट'),
      ),
    );
  }
}

class _PublicPostsPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<PublicPostsService>(
      builder: (context, service, _) {
        final items = service.posts.take(5).toList();
        if (items.isEmpty) {
          return Container(
            height: 80,
            alignment: Alignment.center,
            child: const Text('हाल कुनै सार्वजनिक पोस्ट छैन'),
          );
        }
        return Column(
          children: items
              .map((p) => ListTile(
                    title: Text(p.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Text('${service.computeDisplayedScore(p)}'),
                  ))
              .toList(),
        );
      },
    );
  }
}