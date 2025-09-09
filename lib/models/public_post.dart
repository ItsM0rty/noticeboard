import 'package:flutter/foundation.dart';

class PublicPost {
  final String id;
  final String text;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int score;

  const PublicPost({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.expiresAt,
    required this.score,
  });

  factory PublicPost.create({required String id, required String text, DateTime? createdAt}) {
    final DateTime now = createdAt ?? DateTime.now();
    return PublicPost(
      id: id,
      text: text,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 48)),
      score: 0,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory PublicPost.fromMap(Map<String, dynamic> data, String id) {
    return PublicPost(
      id: id,
      text: data['text'] ?? '',
      createdAt: _dateFromData(data['createdAt']),
      expiresAt: _dateFromData(data['expiresAt']),
      score: (data['score'] ?? 0) is int ? data['score'] as int : int.tryParse('${data['score']}') ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'expiresAt': expiresAt.millisecondsSinceEpoch,
      'score': score,
    };
  }

  PublicPost copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? score,
  }) {
    return PublicPost(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      score: score ?? this.score,
    );
  }
}

DateTime _dateFromData(dynamic value) {
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) {
    final int? parsed = int.tryParse(value);
    if (parsed != null) return DateTime.fromMillisecondsSinceEpoch(parsed);
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}


