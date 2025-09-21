import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/datasources/NetworkImageWithLoader.dart';
import '../../data/models/user.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/auth_service.dart';
import '../pages/boutique_page.dart';
import '../pages/contact_page.dart';
import '../pages/login_page.dart';
import '../pages/profile_page.dart';
import '../pages/vent_stats_page.dart';

class MonDrawer extends StatefulWidget {
  final String? userEmail;

  const MonDrawer({
    Key? key,
    required this.userEmail,
  }) : super(key: key);

  @override
  _MonDrawerState createState() => _MonDrawerState();
}

class _MonDrawerState extends State<MonDrawer> {
  late Future<User> userDetails;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    userDetails = _fetchUserDetails(widget.userEmail ?? '');
  }

  Future<User> _fetchUserDetails(String email) async {
    try {
      UserRepository userRepository = UserRepository();
      List<User> users = await userRepository.getUser(email: email);
      return users.first; // Assuming the list contains one user
    } catch (e) {
      setState(() {
        _hasError = true;
      });
      throw Exception('Failed to load user details: $e');
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await AuthService.logout();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _navigateToPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/drawerc.jpg"),
            fit: BoxFit.fill,
          ),
        ),
        child: Column(
          children: [
            // Header Section with User Info
            Column(
              children: [
                FutureBuilder<User>(
          future: userDetails,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.transparent),
                accountName: Text('Loading...'),
                accountEmail: Text(widget.userEmail ?? ''),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.grey, // Default background color
                  child: Icon(
                    Icons.person, // Default icon for user
                    color: Colors.white, // Icon color
                    size: 50.0, // Icon size
                  ),
                ),
              );
            } else if (snapshot.hasError) {
              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.transparent),
                accountName: Text('Error loading user'),
                accountEmail: Text(widget.userEmail ?? ''),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.grey, // Default background color
                  child: Icon(
                    Icons.error, // Error icon
                    color: Colors.white,
                    size: 50.0,
                  ),
                ),
              );
            } else if (snapshot.hasData) {
              User user = snapshot.data!;
              return UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.transparent),
                accountName: Text(
                  "${ utf8.decode(latin1.encode(user.nom))} ${utf8.decode(latin1.encode(user.prenom))}",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                accountEmail: Text(
                  widget.userEmail ?? '',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                currentAccountPicture: GestureDetector(
                  onTap: () {
                    _navigateToPage(ProfilePage(userEmail: widget.userEmail!));
                  },
                  child: CircleAvatar(
                    radius: 28,
                    child: user.image.isNotEmpty
                        ? NetworkImageWithLoader(user.image, radius: 100)
                        : Icon(
                      Icons.person, // Default user icon if image is empty
                      color: Colors.white,
                      size: 50.0,
                    ),
                  ),
                ),
              );
            }
            return Container();
          },
        ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListTile(
                    title: Text("Mon historique"),
                    onTap: () {
                      _navigateToPage(VentStatsPage(email: widget.userEmail!));
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListTile(
                    title: Text("Contact"),
                    onTap: () {
                      _navigateToPage(ContactPage());
                    },
                  ),
                ),
              ],
            ),

            // Remove or move the Spacer() if you want the "Deconnexion" button higher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100), // Adjust padding here
              child: ListTile(
                title: Text(
                  "Deconnexion",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                onTap: () {
                  _signOut(context);  // Call the sign out function
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

}
