import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer' as developer;

class AuthService {
  final _auth = FirebaseAuth.instance;

  Future<User?> login(String email, String password) async {
    try {
      developer.log("Attempting login for: $email");
      final res = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      developer.log("Login successful: ${res.user?.uid}");
      return res.user;
    } on FirebaseAuthException catch (e) {
      developer.log("Firebase Auth Error: ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      developer.log("General Error during login: $e");
      rethrow;
    }
  }

  Future<User?> signup(String email, String password) async {
    try {
      developer.log("Attempting signup for: $email");
      final res = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      developer.log("Signup successful: ${res.user?.uid}");
      return res.user;
    } on FirebaseAuthException catch (e) {
      developer.log("Firebase Signup Error: ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      developer.log("General Error during signup: $e");
      rethrow;
    }
  }

  void logout() => _auth.signOut();
}
