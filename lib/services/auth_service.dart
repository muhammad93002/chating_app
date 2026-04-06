import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of auth status
  Stream<User?> get userStatus => _auth.authStateChanges();

  // Current user
  User? get currentUser => _auth.currentUser;

  // Register
  Future<UserCredential?> signUp(String email, String password, String name) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user to firestore
      UserModel user = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
      );

      await _firestore.collection('users').doc(user.uid).set(user.toMap());
      return userCredential;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Login
  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user details
  Future<UserModel> getUserDetails(String uid) async {
    var snap = await _firestore.collection('users').doc(uid).get();
    return UserModel.fromMap(snap.data()!);
  }

  // Send password reset
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
