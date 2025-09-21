// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
//
// class AuthRepository {
//   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
//   final GoogleSignIn _googleSignIn = GoogleSignIn();
//
//   // Sign-in with Google
//   Future<User?> signInWithGoogle() async {
//     try {
//       // Trigger the Google Sign-In flow
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
//       if (googleUser == null) {
//         return null; // The user canceled the sign-in
//       }
//
//       // Obtain the authentication details from the Google account
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//
//       // Create a new credential for Firebase using the Google token
//       final AuthCredential credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );
//
//       // Sign in to Firebase with the Google credentials
//       final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);
//       return userCredential.user;
//     } catch (e) {
//       print("Error during Google sign-in: $e");
//       return null;
//     }
//   }
//
//   // Sign-out from Google and Firebase
//   Future<void> signOut() async {
//     await _googleSignIn.signOut();
//     await _firebaseAuth.signOut();
//   }
//
//   // Get the current user
//   User? getCurrentUser() {
//     return _firebaseAuth.currentUser;
//   }
//
//   // Stream the authentication state
//   Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
// }
