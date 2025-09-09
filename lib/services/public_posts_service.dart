import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/public_post.dart';

class PublicPostsService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'public_posts';
  final String _voteStoreKey = 'local_votes';
  final Map<String, int> _localVotes = {}; // postId -> -1|0|+1
  final List<_QueuedVote> _voteQueue = [];
  List<PublicPost> _posts = [];
  bool _isLoading = false;
  String? _error;

  List<PublicPost> get posts => _posts.where((p) => !p.isExpired).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  bool get isLoading => _isLoading;
  String? get error => _error;

  PublicPostsService() {
    _loadLocalVotes();
  }

  Future<void> _loadLocalVotes() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, Object> data = prefs.getKeys().fold({}, (acc, key) {
      if (key.startsWith('vote_')) acc[key] = prefs.getInt(key) ?? 0;
      return acc;
    });
    _localVotes.clear();
    for (final entry in data.entries) {
      final postId = entry.key.replaceFirst('vote_', '');
      _localVotes[postId] = (entry.value as int?) ?? 0;
    }
  }

  Future<void> _saveLocalVote(String postId, int vote) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('vote_$postId', vote);
    _localVotes[postId] = vote;
  }

  int getLocalVote(String postId) => _localVotes[postId] ?? 0;

  int computeDisplayedScore(PublicPost post) => post.score;

  Future<void> fetchPosts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .limit(200)
          .get();
      _posts = snapshot.docs
          .map((d) => PublicPost.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList();
      _isLoading = false;
      notifyListeners();
      await _flushVoteQueue();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch posts: $e';
      notifyListeners();
    }
  }

  Future<String> createPost({required String text}) async {
    final String id = const Uuid().v4();
    final PublicPost post = PublicPost.create(id: id, text: text);
    try {
      await _firestore.collection(_collection).doc(id).set(post.toMap());
      _posts.insert(0, post);
      notifyListeners();
      return id;
    } catch (e) {
      // Offline-first: keep locally, Firestore will sync when online if using persistence; otherwise we keep in memory
      _posts.insert(0, post);
      notifyListeners();
      return id;
    }
  }

  Future<void> vote(String postId, int value) async {
    // Toggle behavior: tapping same value sets to 0
    final int current = getLocalVote(postId);
    final int newValue = current == value ? 0 : value; // -1,0,+1
    await _saveLocalVote(postId, newValue);
    // Optimistic UI: update local score immediately
    final int index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final PublicPost p = _posts[index];
      final int delta = newValue - current; // -1,0,+1 relative change
      _posts[index] = p.copyWith(score: p.score + delta);
      notifyListeners();
      // Queue server update with delta
      _voteQueue.add(_QueuedVote(postId: postId, delta: delta));
      // Best-effort flush
      unawaited(_flushVoteQueue());
    } else {
      // No local post found, still queue server update
      _voteQueue.add(_QueuedVote(postId: postId, delta: newValue - current));
      unawaited(_flushVoteQueue());
    }
  }

  Future<void> _flushVoteQueue() async {
    if (_voteQueue.isEmpty) return;
    final List<_QueuedVote> draining = List.of(_voteQueue);
    _voteQueue.clear();
    for (final q in draining) {
      try {
        await _firestore.runTransaction((tx) async {
          final ref = _firestore.collection(_collection).doc(q.postId);
          final snap = await tx.get(ref);
          if (!snap.exists) return;
          final int currentScore = (snap.data() as Map<String, dynamic>)['score'] ?? 0;
          tx.update(ref, {'score': currentScore + q.delta});
        });
      } catch (_) {
        // Put back to queue for later retry
        _voteQueue.add(q);
      }
    }
  }
}

class _QueuedVote {
  final String postId;
  final int delta;
  _QueuedVote({required this.postId, required this.delta});
}


