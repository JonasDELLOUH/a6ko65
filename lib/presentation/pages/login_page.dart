import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';
import '../widgets_components/login_button.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // No need to check user data in initState anymore, as it only affects when logging in
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    setState(() => _isLoading = true);
    try {
      await AuthService().signInWithGoogle();
      final userData = await AuthService.getUserData();

      if (userData != null && mounted) {
        print("User data: $userData");
        // Delay navigation to ensure the state change is completed
        await Future.delayed(Duration(milliseconds: 500));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(user: User(
              email: userData['email'] ?? '',
              displayName: userData['name'] ?? '',
              avatar: userData['avatar'] ?? '',
            )),
          ),
        );
      }
    } catch (e) {
      print(e);
      // Show error dialog only when login fails
      // _showErrorDialog('Une erreur est survenue, veuillez réessayer.', e.toString());
      _showErrorDialog('Erreur de connexion', "Veuillez réessayer");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGitHub(BuildContext context) async {
    setState(() => _isLoading = true);
    try {
      await AuthService().signInWithGitHub();
      final userData = await AuthService.getUserData();

      if (userData != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(user: User(
              email: userData['email'] ?? '',
              displayName: userData['name'] ?? '',
              avatar: userData['avatar'] ?? '',
            )),
          ),
        );
      }
    } catch (e) {
      print(e);
      // Show error dialog only when login fails
      _showErrorDialog('GitHub Sign-In Failed', e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(ctx).pop();
              // Optionally navigate to the login page or perform another action
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          _buildMainContent(),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Padding(
      padding: EdgeInsets.zero,
      child: Container(
        height: double.maxFinite,
        width: double.maxFinite,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/tradio.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Bienvenue",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 50),
            _buildLoginCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 450,
        width: 315,
        color: Colors.transparent,
        child: Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Container(),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.2),
                  ],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 35),
                  _buildLoginHeader(),
                  const SizedBox(height: 45),
                  _buildLoginButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginHeader() {
    return Column(
      children: [
        const Text(
          "Connectez-vous",
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "Inscrivez ou connectez-vous \n en un clique",
          style: TextStyle(fontSize: 15, color: Colors.white),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginButtons() {
    return Column(
      children: [
        Loginbutton(
          imageicon: 'assets/images/search.png',
          titre: "Se connecter avec google",
          onPresseds: () => _signInWithGoogle(context),
        ),
        // const SizedBox(height: 10),
        // Loginbutton(
        //   imageicon: 'assets/images/github.png',
        //   titre: "Se connecter avec GitHub",
        //   onPresseds: () => _signInWithGitHub(context),
        // ),
        // Remove other buttons or keep as placeholders
      ],
    );
  }
}
