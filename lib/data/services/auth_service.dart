// import 'dart:convert';
// // import 'package:flutter_web_auth/flutter_web_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:http/http.dart' as http;
//
// import '../../core/constants.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../repositories/user_repository.dart';
//
// class AuthService {
//   // static final String _googleClientId = Constants.googleClientId;
//   final String _githubClientId = Constants.githubClientId;
//   final String _callbackUrlScheme = Constants.callbackUrlScheme;
//   static const String _authTokenKey = 'auth_token';
//   static const String _userDataKey = 'user_data';
//
//
//   final GoogleSignIn _googleSignIn = GoogleSignIn();
//   final UserRepository _userRepository = UserRepository();
//
//   static Future<void> saveAuthToken(String token) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_authTokenKey, token);
//   }
//
//
//   static Future<String?> getAuthToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_authTokenKey);
//   }
//
//   static Future<void> saveUserData(Map<String, dynamic> userData) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_userDataKey, jsonEncode(userData));
//   }
//
//   static Future<Map<String, dynamic>?> getUserData() async {
//     final prefs = await SharedPreferences.getInstance();
//     final userDataString = prefs.getString(_userDataKey);
//     if (userDataString != null) {
//       return jsonDecode(userDataString);
//     }
//     return null;
//   }
//
//
//   static Future<void> logout() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_authTokenKey);
//     await prefs.remove(_userDataKey);
//     await prefs.clear();
//   }
//
//   Future<void> signInWithGoogle() async {
//     try {
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
//       if (googleUser == null) {
//         throw Exception("Google sign-in was cancelled.");
//       }
//
//       print("Google sign-in successful, user: $googleUser");
//
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final String token = googleAuth.accessToken ?? '';
//
//       if (token.isNotEmpty) {
//         await saveAuthToken(token);
//
//         final email = googleUser.email;
//         if (email.isNotEmpty) {
//           final userData = await _userRepository.getUser(email: email);
//           print("User data: $userData");
//           if (userData.isNotEmpty) {
//             await saveUserData(userData.first.toJson());
//           } else {
//             throw Exception("User data is empty.");
//           }
//         } else {
//           throw Exception("User email is empty.");
//         }
//       }
//       print("Google sign-in successful, token saved!");
//     } catch (e) {
//       throw Exception("Error during Google sign-in: $e");
//     }
//   }
//
//   Future<void> signInWithGitHub() async {
//     final url = Uri.https('github.com', '/login/oauth/authorize', {
//       'client_id': _githubClientId,
//       'redirect_uri': '$_callbackUrlScheme:/oauth2redirect',
//       'scope': 'user',
//     });
//
//     // final result = await FlutterWebAuth.authenticate(
//     //   url: url.toString(),
//     //   callbackUrlScheme: _callbackUrlScheme,
//     // );
//
//     final code = Uri.parse("result").queryParameters['code'];
//     if (code != null) {
//       await sendCodeToBackend(code, 'github');
//     }
//   }
//
//   Future<void> sendCodeToBackend(String code, String provider) async {
//
//     final response = await http.post(
//       Uri.parse('$_callbackUrlScheme/auth/$provider/callback'),
//       body: {'code': code},
//     );
//
//     if (response.statusCode == 200) {
//
//       print('Authentication successful');
//     } else {
//       print("yes");
//       print(response.body);
//       print('Authentication failed');
//     }
//   }
// }

import 'dart:convert';
import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../repositories/user_repository.dart';

class AuthService {
  final String _baseUrl = Constants.baseUrl;
  final String _githubClientId = Constants.githubClientId;
  final String _callbackUrlScheme = Constants.callbackUrlScheme;
  static const String _authTokenKey = 'auth_token';
  static const String _userDataKey = 'user_data';

  final UserRepository _userRepository = UserRepository();

  static Future<void> saveAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authTokenKey, token);
  }

  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(userData));
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_userDataKey);
    if (userDataString != null) {
      return jsonDecode(userDataString);
    }
    return null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
    await prefs.remove(_userDataKey);
    await prefs.clear();
  }

  Future<void> signInWithGoogle() async {
    try {
      late GoogleSignIn _googleSignIn;

      if(Platform.isIOS){
        _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile', 'openid'],
          clientId:
          '790057729857-sbp61km052a3mtqo8spebgftfodqd9ng.apps.googleusercontent.com',
        );
      } else{
        _googleSignIn = GoogleSignIn();
      }

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception("Google sign-in was cancelled.");
      }

      print("Google sign-in successful, user: $googleUser");

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String token = googleAuth.accessToken ?? '';

      if (token.isNotEmpty) {
        await saveAuthToken(token);

        final email = googleUser.email;
        if (email.isNotEmpty) {
          // Step 1: Check if the user already exists in the backend
          final existingUserData = await _userRepository.getUser(email: email);
          print("Existing User data: $existingUserData");

          // Step 2: If user does not exist, create new user
          if (existingUserData.isEmpty) {
            // Validate that the Google user data has necessary fields
            if (googleUser.displayName == null || googleUser.displayName!.isEmpty) {
              throw Exception("Google account has no display name. Cannot create user.");
            }

            final nameParts = googleUser.displayName!.split(' ');
            final prenom = nameParts.isNotEmpty ? nameParts[0] : '';
            final nom = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

            print("User data: $prenom $nom");
            // Ensure both first name (prenom) and last name (nom) are present
            if (prenom.isEmpty || nom.isEmpty) {
              throw Exception("User data is incomplete: Missing first name or last name.");
            }

            final newUser = await _createNewUser(googleUser);

            await saveUserData(newUser);
            print("User created successfully: $newUser");
          } else {
            if (existingUserData.first.prenom == null || existingUserData.first.nom == null || existingUserData.first.type == null) {
              throw Exception("Existing user data is incomplete. Missing essential fields.");
            }

            await saveUserData(existingUserData.first.toJson());
            print("User data fetched successfully: $existingUserData");
          }
        } else {
          throw Exception("User email is empty.");
        }
      }
      print("Google sign-in successful, token saved!");
    } catch (e) {
      throw Exception("Error during Google sign-in: $e");
    }
  }


  Future<Map<String, dynamic>> _createNewUser(GoogleSignInAccount googleUser) async {
    // Split the displayName properly to ensure you get both first name and last name
    final nameParts = googleUser.displayName?.split(' ') ?? [];
    final prenom = nameParts.isNotEmpty ? nameParts[0] : '';
    final nom = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final userData = {
      'nom': nom,  // Last name
      'prenom': prenom,  // First name
      'email': googleUser.email,
      'image': googleUser.photoUrl ?? '',
      'type': 'client',  // Make sure 'type' is set
      'completed': true,
      'createdAt': DateTime.now().toIso8601String(),
      'provider': 'google',
    };

    final response = await http.post(
      Uri.parse('$_baseUrl/api/user/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      if (responseData['success'] == true) {
        return responseData;
      }
    } else {
      throw Exception("Error creating new user: ${response.body}");
    }
    throw Exception("Failed to create user: Invalid response format");
  }


  Future<void> signInWithGitHub() async {
    final url = Uri.https('github.com', '/login/oauth/authorize', {
      'client_id': _githubClientId,
      'redirect_uri': '$_callbackUrlScheme:/oauth2redirect',
      'scope': 'user',
    });

    final code = Uri.parse("result").queryParameters['code'];
    if (code != null) {
      await sendCodeToBackend(code, 'github');
    }
  }

  Future<void> sendCodeToBackend(String code, String provider) async {
    final response = await http.post(
      Uri.parse('$_callbackUrlScheme/auth/$provider/callback'),
      body: {'code': code},
    );

    if (response.statusCode == 200) {
      print('Authentication successful');
    } else {
      print("Authentication failed");
      print(response.body);
    }
  }
}
