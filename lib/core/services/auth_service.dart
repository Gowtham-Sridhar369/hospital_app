import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // SIGN UP
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await cred.user!.updateDisplayName(name);

      UserModel user = UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email,
        role: role,
      );

      await _firestore.saveUser(user);

      return user;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // LOGIN
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return await _firestore.getUser(cred.user!.uid);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}