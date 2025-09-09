class Post {
  final String id;
  final String title;
  final String content;
  final String author;
  final String category;
  final DateTime createdAt;
  final bool isUrgent;
  final List<String> tags;
  final String? imageUrl;

  Post({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.category,
    required this.createdAt,
    this.isUrgent = false,
    this.tags = const [],
    this.imageUrl,
  });

  factory Post.fromMap(Map<String, dynamic> data, String id) {
    return Post(
      id: id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      author: data['author'] ?? '',
      category: data['category'] ?? 'General',
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] ?? 0),
      isUrgent: data['isUrgent'] ?? false,
      tags: List<String>.from(data['tags'] ?? []),
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'author': author,
      'category': category,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isUrgent': isUrgent,
      'tags': tags,
      'imageUrl': imageUrl,
    };
  }

  Post copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    String? category,
    DateTime? createdAt,
    bool? isUrgent,
    List<String>? tags,
    String? imageUrl,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isUrgent: isUrgent ?? this.isUrgent,
      tags: tags ?? this.tags,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}