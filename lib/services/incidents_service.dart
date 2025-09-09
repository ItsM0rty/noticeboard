import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/incident.dart';

class IncidentsService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'incidents';

  List<Incident> _incidents = [];
  bool _isLoading = false;
  String? _error;

  List<Incident> get incidents => _incidents.where((i) => !i.isExpired).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchIncidents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .limit(200)
          .get();
      _incidents = snapshot.docs
          .map((d) => Incident.fromMap(d.data() as Map<String, dynamic>, d.id))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to fetch incidents: $e';
      notifyListeners();
    }
  }

  Future<String> createIncident({
    required IncidentCategory category,
    required String text,
    double? coarseLat,
    double? coarseLon,
    XFile? media,
  }) async {
    final String id = const Uuid().v4();
    final Incident incident = Incident.create(
      id: id,
      category: category,
      text: text,
      coarseLat: coarseLat,
      coarseLon: coarseLon,
      mediaUri: media?.path,
    );
    try {
      await _firestore.collection(_collection).doc(id).set(incident.toMap());
      _incidents.insert(0, incident);
      notifyListeners();
      return id;
    } catch (e) {
      _incidents.insert(0, incident);
      notifyListeners();
      return id;
    }
  }
}


