import 'package:cloud_firestore/cloud_firestore.dart';

class MatchService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<DocumentSnapshot>> findTopMatches(List<double> queryVector) async {
    // Perform the semantic vector search
    final querySnapshot = await _db.collection('found_items')
        .findNearest(
          'embedding', 
          Vector(queryVector), 
          limit: 5, 
          distanceMeasure: DistanceMeasure.cosine,
        )
        .get();

    // Filter by confidence threshold (e.g., score > 0.85)
    return querySnapshot.docs.where((doc) {
      final score = doc.data()['metadata']['distance']; // Distance measure
      return score < 0.15; // In Cosine distance, smaller is closer
    }).toList();
  }
}