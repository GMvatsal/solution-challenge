import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Handles Firebase Authentication — Google Sign-In with anonymous fallback.
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Returns the currently signed-in [User], or null if not authenticated.
  static User? get currentUser => _auth.currentUser;

  /// Stream of auth-state changes (sign-in / sign-out events).
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Signs in with Google OAuth.
  /// Returns the signed-in [User] on success, or null if the user cancelled.
  /// Throws a [FirebaseAuthException] on failure.
  static Future<User?> signInWithGoogle() async {
    final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
    if (googleAccount == null) {
      // User cancelled the sign-in flow
      return null;
    }

    final GoogleSignInAuthentication googleAuth =
        await googleAccount.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential =
        await _auth.signInWithCredential(credential);
    return userCredential.user;
  }

  /// Signs in anonymously as a fallback when Google Sign-In is unavailable.
  /// Returns the signed-in [User].
  static Future<User?> signInAnonymously() async {
    final UserCredential userCredential = await _auth.signInAnonymously();
    return userCredential.user;
  }

  /// Tries Google Sign-In first; falls back to anonymous auth on any error.
  /// This is the primary method to call from the UI.
  static Future<User?> signInWithGoogleOrAnonymous() async {
    try {
      final user = await signInWithGoogle();
      if (user != null) return user;
      // Cancelled — fall through to anonymous
    } catch (_) {
      // Google Sign-In unavailable (e.g. web without OAuth config) — fall through
    }
    return signInAnonymously();
  }

  /// Signs the current user out of both Firebase and Google.
  static Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }
}
