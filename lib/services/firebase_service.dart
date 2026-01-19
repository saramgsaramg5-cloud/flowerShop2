import 'package:firebase_auth/firebase_auth.dart';

///التعامل مع تسجيل الدخول – إنشاء حساب – تسجيل الخروج
/// باستخدام Firebase Authentication
///
///نستخدم Service
///نفصل المنطق (Firebase)
/// عن الواجهة (UI) , أسهل للصيانة والتعديل
///
/// هذا الكلاس مسؤول عن
/// - تسجيل مستخدم جديد
/// - تسجيل دخول مستخدم
/// - تسجيل الخروج
/// - معرفة حالة المستخدم (مسجل / غير مسجل)
///

class FirebaseService {
  ///ينشئ اتصال مع Firebase Authentication
  /// _auth هو الكائن الذي نتعامل معه دائمًا
  /// _ تعني --> متغير خاص داخل هذا الكلاس فقط
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ///يرسل تحديث كل مرة
  ///المستخدم يسجل دخول ,  المستخدم يسجل خروج
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  ///جلب المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  // Sign Up
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      if (result.user != null) {
        await result.user!.updateDisplayName(name);
      }

      return result;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unknown error occurred.';
    }
  }

  // Sign In
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unknown error occurred.';
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Helper to handle Firebase Auth Exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is failing format validation.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
