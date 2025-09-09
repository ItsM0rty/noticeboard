import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/public_posts_service.dart';

class PublicPostsWriteScreen extends StatefulWidget {
  const PublicPostsWriteScreen({super.key});

  @override
  State<PublicPostsWriteScreen> createState() => _PublicPostsWriteScreenState();
}

class _PublicPostsWriteScreenState extends State<PublicPostsWriteScreen> {
  final _controller = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > 180) return;
    setState(() => _submitting = true);
    try {
      await context.read<PublicPostsService>().createPost(text: text);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('पोस्ट असफल: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('पोस्ट लेख्नुहोस्')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLength: 180,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'टेक्स्ट',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const CircularProgressIndicator()
                    : const Text('पोस्ट पठाउनुहोस्'),
              ),
            )
          ],
        ),
      ),
    );
  }
}


