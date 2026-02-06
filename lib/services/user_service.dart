import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer' as developer;
import '../models/user_model.dart';

class UserService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<AppUser?> getUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        developer.log("No user logged in for UserService");
        return null;
      }

      developer.log("Fetching user data for UID: ${user.uid}");
      final doc = await _db.collection('users').doc(user.uid).get();
      
      if (doc.exists && doc.data() != null) {
        return AppUser.fromMap(doc.data()!);
      } else {
        developer.log("User document does not exist, creating default");
        final newUser = AppUser(uid: user.uid, email: user.email ?? '');
        await updateUserData(newUser);
        return newUser;
      }
    } catch (e) {
      developer.log("Error in getUserData: $e");
      return null;
    }
  }

  Future<void> updateUserData(AppUser user) async {
    try {
      await _db.collection('users').doc(user.uid).set(
        user.toMap(), 
        SetOptions(merge: true)
      );
    } catch (e) {
      developer.log("Error in updateUserData: $e");
      rethrow;
    }
  }
}
