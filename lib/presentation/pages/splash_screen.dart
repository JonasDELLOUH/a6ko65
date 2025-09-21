import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';
import 'login_page.dart';
import 'home_page.dart'; // Import your HomePage

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isCheckingAuth = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  // Future<void> _checkAuthStatus() async {
  //   if (_isCheckingAuth) return;
  //
  //   setState(() => _isCheckingAuth = true);
  //
  //   // Add a small delay for minimum splash screen display time
  //   await Future.delayed(const Duration(seconds: 2));
  //
  //   final token = await AuthService.getAuthToken();
  // if (mounted) {
  //   final user = token != null ? await _getUserFromToken() : null;
  //   if (user != null) {
  //     Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (context) => HomePage(user: user)),
  //     );
  //   } else {
  //     Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(builder: (context) => const LoginPage()),
  //     );
  //   }
  // }
  // }

  Future<void> _checkAuthStatus() async {
    if (_isCheckingAuth) return;

    setState(() => _isCheckingAuth = true);

    // Add a small delay for minimum splash screen display time
    await Future.delayed(const Duration(seconds: 2));

    final user = await AuthService.getUserData(); // Fetch user data

    if (mounted) {
      // If user is not null, navigate to HomePage; otherwise, LoginPage
      if (user != null) {
        print(user);
        final User currentUser = User(
          email: user['email'] ?? '',
          displayName: user['name'] ?? '',
          avatar: user['avatar'] ?? '',
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(user: currentUser),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }


  Future<User?> _getUserFromToken() async {
    final userData = await AuthService.getUserData();
    return User(
      email: userData?['email'] ?? '',
      displayName: userData?['name'] ?? '',
      avatar: userData?['avatar'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.zero,
        child: Container(
          height: double.maxFinite,
          width: double.maxFinite,
          decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage("assets/images/tradio.jpg"),
                fit: BoxFit.cover
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ... Keep all your existing UI elements unchanged ...
              Padding(
                padding: const EdgeInsets.only(left: 15, top: 70),
                child: ClipRRect(
                  /* Your existing blur container */
                ),
              ),
              const SizedBox(height: 35),
              Padding(
                padding: const EdgeInsets.only(left: 9),
                child: Column(
                  /* Your existing text elements */
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 130, bottom: 70),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 45,
                    width: 200,
                    color: const Color(0xff588470),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                              color: const Color(0xff84BAA1),
                              borderRadius: BorderRadius.circular(15)
                          ),
                          child: _isCheckingAuth
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          )
                              : const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: _checkAuthStatus,
                          child: Text(
                            "Commencer",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.white
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}