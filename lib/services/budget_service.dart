import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/budget_model.dart';

class BudgetService {
  final _db = FirebaseFirestore.instance;
  
  // Dynamic getter for UID
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<List<Budget>> getBudgets() {
    final uid = _uid;
    if (uid == null) return Stream.value([]);
    
    return _db
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Budget.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> addBudget(Budget budget) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .add(budget.toMap());
  }

  Future<void> updateBudget(Budget budget) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .doc(budget.id)
        .update(budget.toMap());
  }

  Future<void> deleteBudget(String budgetId) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('budgets')
        .doc(budgetId)
        .delete();
  }
}
