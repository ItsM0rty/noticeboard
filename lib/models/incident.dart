import 'package:flutter/foundation.dart';

enum IncidentCategory { injury, hazard, blocked, safe }

IncidentCategory incidentCategoryFromString(String value) {
  switch (value) {
    case 'injury':
      return IncidentCategory.injury;
    case 'hazard':
      return IncidentCategory.hazard;
    case 'blocked':
      return IncidentCategory.blocked;
    case 'safe':
      return IncidentCategory.safe;
    default:
      return IncidentCategory.hazard;
  }
}

String incidentCategoryToString(IncidentCategory category) {
  switch (category) {
    case IncidentCategory.injury:
      return 'injury';
    case IncidentCategory.hazard:
      return 'hazard';
    case IncidentCategory.blocked:
      return 'blocked';
    case IncidentCategory.safe:
      return 'safe';
  }
}

class Incident {
  final String id;
  final IncidentCategory category;
  final String text; // <= 140
  final double? coarseLat;
  final double? coarseLon;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? mediaUri;

  const Incident({
    required this.id,
    required this.category,
    required this.text,
    required this.createdAt,
    required this.expiresAt,
    this.coarseLat,
    this.coarseLon,
    this.mediaUri,
  });

  factory Incident.create({
    required String id,
    required IncidentCategory category,
    required String text,
    double? coarseLat,
    double? coarseLon,
    String? mediaUri,
    DateTime? createdAt,
  }) {
    final DateTime now = createdAt ?? DateTime.now();
    return Incident(
      id: id,
      category: category,
      text: text,
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 48)),
      coarseLat: coarseLat,
      coarseLon: coarseLon,
      mediaUri: mediaUri,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory Incident.fromMap(Map<String, dynamic> data, String id) {
    return Incident(
      id: id,
      category: incidentCategoryFromString(data['category'] ?? 'hazard'),
      text: data['text'] ?? '',
      coarseLat: (data['coarse_lat'] as num?)?.toDouble(),
      coarseLon: (data['coarse_lon'] as num?)?.toDouble(),
      createdAt: _dateFromData(data['createdAt']),
      expiresAt: _dateFromData(data['expiresAt']),
      mediaUri: data['media_uri'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': incidentCategoryToString(category),
      'text': text,
      'coarse_lat': coarseLat,
      'coarse_lon': coarseLon,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'expiresAt': expiresAt.millisecondsSinceEpoch,
      'media_uri': mediaUri,
    };
  }

  Incident copyWith({
    String? id,
    IncidentCategory? category,
    String? text,
    double? coarseLat,
    double? coarseLon,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? mediaUri,
  }) {
    return Incident(
      id: id ?? this.id,
      category: category ?? this.category,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      coarseLat: coarseLat ?? this.coarseLat,
      coarseLon: coarseLon ?? this.coarseLon,
      mediaUri: mediaUri ?? this.mediaUri,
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


