import 'package:flutter/material.dart';
import '../../data/models/user.dart'; // Import the User model
import '../../data/repositories/user_repository.dart';
import '../utils/articlestext_styles.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final String userEmail;

  const ProfilePage({super.key, required this.userEmail});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<List<User>> _userDetails;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _userDetails = _fetchUserDetails(widget.userEmail);
  }

  void _retryFetchUserDetails() {
    setState(() {
      _hasError = false;
    });
    _userDetails = _fetchUserDetails(widget.userEmail);
  }

  Future<List<User>> _fetchUserDetails(String email) async {
    try {
      UserRepository userRepository = UserRepository();
      List<User> users = await userRepository.getUser(email: email);
      return users;
    } catch (e) {
      setState(() {
        _hasError = true;
      });
      throw Exception('Failed to load user details: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("PROFILE", style: ArticlestextStyles.titre)),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                    color: const Color(0xff198754).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))),
      ),
      body: SafeArea(
        top: true,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _hasError
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, color: Colors.red, size: 40),
                SizedBox(height: 10),
                Text(
                  'Failed to load user details.\nPlease check your network connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _retryFetchUserDetails,
                  child: Text('Retry'),
                ),
              ],
            ),
          )
              : FutureBuilder<List<User>>(
            future: _userDetails,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: Color(0xff5ca786),));
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('No user data available.'));
              } else {
                User user = snapshot.data!.first;

                return Column(
                  children: [
                    // Profile Image Section
                    Card(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      color: const Color(0xff5ca786),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(75),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: CircleAvatar(
                          radius: 75, // Adjust the size of the circle
                          backgroundImage: NetworkImage(user.image), // Image URL
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // User Name and Email
                    Text(
                      "${user.nom} ${user.prenom}",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xff5ca786),
                      ),
                    ),
                    const Divider(
                      height: 44,
                      thickness: 1,
                      indent: 24,
                      endIndent: 24,
                      color: Color(0xFFE0E3E7),
                    ),

                    // Edit Profile Button
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE0E3E7),
                            width: 2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.account_circle_outlined,
                                color: Color(0xff5ca786),
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProfilePage(
                                        userEmail: widget.userEmail,
                                        initialNom: user.nom,
                                        initialPrenom: user.prenom,
                                        initialImage: user.image,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Editer le profil',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF14181B),
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE0E3E7),
                            width: 2,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.settings_outlined,
                                color: Color(0xff5ca786),
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Preferences',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF14181B),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Log Out Button
                    // ElevatedButton(
                    //   onPressed: () async {
                    //     // Implement log out logic here (e.g., clear auth tokens)
                    //     ScaffoldMessenger.of(context).showSnackBar(
                    //       const SnackBar(content: Text('Logged out successfully')),
                    //     );
                    //   },
                    //   style: ElevatedButton.styleFrom(
                    //     shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(38),
                    //     ),
                    //     padding: const EdgeInsets.symmetric(vertical: 14),
                    //   ),
                    //   child: const Text(
                    //     'Log Out',
                    //     style: TextStyle(
                    //       fontSize: 16,
                    //       fontWeight: FontWeight.normal,
                    //       color: Color(0xFF14181B),
                    //     ),
                    //   ),
                    // ),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
