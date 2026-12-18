import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  late final FirebaseAuth _firebaseAuth;
  late final GoogleSignIn _googleSignIn;

  UserModel? _mockUser;
  final StreamController<UserModel?> _mockAuthStreamController =
      StreamController<UserModel?>.broadcast();

  AuthService() {
    _googleSignIn = GoogleSignIn();
    try {
      _firebaseAuth = FirebaseAuth.instance;
    } catch (_) {}
  }

  bool _isFirebaseAvailable() {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Stream<UserModel?> get authStateChanges {
    if (_isFirebaseAvailable()) {
      return _firebaseAuth.authStateChanges().map((User? user) {
        if (user == null) return null;
        return UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );
      });
    } else {
      return _mockAuthStreamController.stream;
    }
  }

  UserModel? get currentUser {
    if (_isFirebaseAvailable()) {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;
      return UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
      );
    } else {
      return _mockUser;
    }
  }

  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (_isFirebaseAvailable()) {
      final UserCredential credential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user != null) {
        return UserModel(
          uid: user.uid,
          email: user.email ?? email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
        );
      }
      return null;
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockUser = UserModel(
        uid: 'user_${email.hashCode}',
        email: email,
        displayName: email.split('@').first,
      );
      _mockAuthStreamController.add(_mockUser);
      return _mockUser;
    }
  }

  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (_isFirebaseAvailable()) {
      final UserCredential credential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = credential.user;
      if (user != null) {
        if (displayName != null && displayName.isNotEmpty) {
          await user.updateDisplayName(displayName);
        }
        return UserModel(
          uid: user.uid,
          email: user.email ?? email,
          displayName: displayName ?? user.displayName,
          photoUrl: user.photoURL,
        );
      }
      return null;
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockUser = UserModel(
        uid: 'user_${email.hashCode}',
        email: email,
        displayName: displayName ?? email.split('@').first,
      );
      _mockAuthStreamController.add(_mockUser);
      return _mockUser;
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    if (_isFirebaseAvailable()) {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user != null) {
        return UserModel(
          uid: user.uid,
          email: user.email ?? googleUser.email,
          displayName: user.displayName ?? googleUser.displayName,
          photoUrl: user.photoURL ?? googleUser.photoUrl,
        );
      }
      return null;
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
      _mockUser = const UserModel(
        uid: 'google_user_demo_123',
        email: 'google.user@example.com',
        displayName: 'Google User',
        photoUrl: null,
      );
      _mockAuthStreamController.add(_mockUser);
      return _mockUser;
    }
  }

  Future<void> signOut() async {
    if (_isFirebaseAvailable()) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
      await _firebaseAuth.signOut();
    } else {
      _mockUser = null;
      _mockAuthStreamController.add(null);
    }
  }
}
