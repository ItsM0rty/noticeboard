import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/public_posts_service.dart';
import 'public_posts_write_screen.dart';

class PublicPostsScreen extends StatefulWidget {
  const PublicPostsScreen({super.key});

  @override
  State<PublicPostsScreen> createState() => _PublicPostsScreenState();
}

class _PublicPostsScreenState extends State<PublicPostsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PublicPostsService>().fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('सार्वजनिक पोस्ट'),
      ),
      body: Consumer<PublicPostsService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (service.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(service.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => service.fetchPosts(),
                    child: const Text('फेरि प्रयास गर्नुहोस्'),
                  )
                ],
              ),
            );
          }
          final posts = service.posts;
          if (posts.isEmpty) {
            return Center(
              child: Text(
                'कुनै पोस्ट छैन',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => service.fetchPosts(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final p = posts[index];
                final displayedScore = service.computeDisplayedScore(p);
                final localVote = service.getLocalVote(p.id);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.text, style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('MMM dd, yyyy • hh:mm a').format(p.createdAt),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.arrow_upward, color: localVote == 1 ? Colors.greenAccent : Colors.grey),
                                  onPressed: () => context.read<PublicPostsService>().vote(p.id, 1),
                                  tooltip: 'समर्थन',
                                ),
                                Text('$displayedScore', style: Theme.of(context).textTheme.titleMedium),
                                IconButton(
                                  icon: Icon(Icons.arrow_downward, color: localVote == -1 ? Colors.redAccent : Colors.grey),
                                  onPressed: () => context.read<PublicPostsService>().vote(p.id, -1),
                                  tooltip: 'असमर्थन',
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PublicPostsWriteScreen()),
          );
        },
        icon: const Icon(Icons.edit),
        label: const Text('पोस्ट लेख्नुहोस्'),
      ),
    );
  }
}


