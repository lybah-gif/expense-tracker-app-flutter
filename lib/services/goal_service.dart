import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goal_model.dart';

class GoalService {
  final _db = FirebaseFirestore.instance;
  
  // Dynamic getter for UID
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<List<Goal>> getGoals() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);
    
    return _db
        .collection('users')
        .doc(uid)
        .collection('goals')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Goal.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addGoal(Goal goal) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('goals')
        .add(goal.toMap());
  }

  Future<void> updateGoal(Goal goal) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('goals')
        .doc(goal.id)
        .update(goal.toMap());
  }

  Future<void> deleteGoal(String goalId) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('goals')
        .doc(goalId)
        .delete();
  }
}
