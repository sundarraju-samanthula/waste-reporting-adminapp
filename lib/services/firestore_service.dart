import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getReports() {
    return _db
        .collection("reports")
        .orderBy("created_at", descending: true)
        .snapshots();
  }

  Future<void> updateReport(String docId, Map<String, dynamic> data) async {
    await _db.collection("reports").doc(docId).update(data);
  }
}
