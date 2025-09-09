import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/post.dart';

class FirestoreService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Post> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Categories for protest coordination
  static const List<String> categories = [
    'Emergency',
    'Location',
    'Medical',
    'Legal Aid',
    'Resources',
    'Updates',
  ];

  Future<void> fetchPosts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(30) // Reduced limit for faster loading during protests
          .get();

      _posts = snapshot.docs
          .map((doc) => Post.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to fetch posts: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPost(Post post) async {
    try {
      await _firestore.collection('posts').add(post.toMap());
      await fetchPosts(); // Refresh the list
    } catch (e) {
      _error = 'Failed to add post: $e';
      notifyListeners();
    }
  }

  Future<void> updatePost(String postId, Post updatedPost) async {
    try {
      await _firestore.collection('posts').doc(postId).update(updatedPost.toMap());
      await fetchPosts(); // Refresh the list
    } catch (e) {
      _error = 'Failed to update post: $e';
      notifyListeners();
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
      await fetchPosts(); // Refresh the list
    } catch (e) {
      _error = 'Failed to delete post: $e';
      notifyListeners();
    }
  }

  List<Post> getPostsByCategory(String category) {
    return _posts.where((post) => post.category == category).toList();
  }

  List<Post> getUrgentPosts() {
    return _posts.where((post) => post.isUrgent).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}