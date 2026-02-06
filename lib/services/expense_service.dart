import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense_model.dart';

class ExpenseService {
  final _db = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<List<Expense>> fetchExpenses() async {
    final uid = _uid;
    if (uid == null) return [];

    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .orderBy('date', descending: true)
        .get();

    return snap.docs
        .map((d) => Expense.fromMap(d.id, d.data()))
        .toList();
  }

  Future<void> addExpense(Expense expense) async {
    final uid = _uid;
    if (uid == null) throw Exception("User must be logged in");

    await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .add(expense.toMap());
  }

  Future<void> updateExpense(Expense expense) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(expense.id)
        .update(expense.toMap());
  }

  Future<void> deleteExpense(String expenseId) async {
    final uid = _uid;
    if (uid == null) throw Exception("User not logged in");
    await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }
}
