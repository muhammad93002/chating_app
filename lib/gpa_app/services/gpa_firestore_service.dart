import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/gpa_models.dart';

class GPAFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  // Stream of Semesters
  Stream<List<Semester>> getSemesters() {
    if (uid == null) return Stream.value([]);
    
    return _db
        .collection('users')
        .doc(uid)
        .collection('semesters')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Semester.fromMap(doc.data()))
            .toList());
  }

  // Add Semester
  Future<void> saveSemester(Semester semester) async {
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('semesters')
        .doc(semester.id)
        .set(semester.toMap());
  }

  // Delete Semester
  Future<void> deleteSemester(String semesterId) async {
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('semesters')
        .doc(semesterId)
        .delete();
  }

  // Update GPA Goal/Target
  Future<void> updateGPATarget(double target) async {
    if (uid == null) return;

    await _db.collection('users').doc(uid).set({
      'gpa_target': target,
    }, SetOptions(merge: true));
  }

  // Get GPA Target
  Stream<double> getGPATarget() {
    if (uid == null) return Stream.value(0.0);

    return _db.collection('users').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return (snapshot.data()!['gpa_target'] ?? 0.0).toDouble();
      }
      return 0.0;
    });
  }
}
