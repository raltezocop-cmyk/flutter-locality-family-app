import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = firebase_auth.FirebaseAuth.instance;
  final _database = FirebaseDatabase.instance.ref();

  User? _currentUser;
  bool _isAdmin = false;
  bool _isLoading = true;

  User? get currentUser => _currentUser;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _auth.authStateChanges().listen((firebase_auth.User? firebaseUser) async {
      if (firebaseUser != null) {
        await _loadUserData(firebaseUser.uid);
      } else {
        _currentUser = null;
        _isAdmin = false;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final snapshot = await _database.child('users').child(uid).get();
      if (snapshot.exists) {
        _currentUser = User.fromMap(Map<String, dynamic>.from(snapshot.value as Map));
        _isAdmin = _currentUser?.isAdmin ?? false;
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<String?> registerAdmin(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = User(
        uid: userCredential.user!.uid,
        email: email,
        isAdmin: true,
        createdAt: DateTime.now(),
      );

      await _database.child('users').child(user.uid).set(user.toMap());
      _currentUser = user;
      _isAdmin = true;
      notifyListeners();
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> loginUser(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _loadUserData(userCredential.user!.uid);
      notifyListeners();
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> registerEditor(
    String email,
    String password,
    String name,
    String phone,
    String localityId,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = User(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
        phone: phone,
        isAdmin: false,
        assignedLocality: localityId,
        createdAt: DateTime.now(),
      );

      await _database.child('users').child(user.uid).set(user.toMap());
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    _isAdmin = false;
    notifyListeners();
  }
}