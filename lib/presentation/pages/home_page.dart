import 'package:a6ko/presentation/pages/test_notification_page.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../state/app_state.dart';
import 'acceuil_page.dart';
import 'favori_page.dart';
import 'login_page.dart';
import 'notification_page.dart';

class User {
  late final String email;
  late final String displayName;
  late final String? avatar;

  User({
    required this.email,
    required this.displayName,
    this.avatar,
  });
}

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<Widget> pages;
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);

    // Fetch data asynchronously
    appState.fetchPanierList(widget.user.email);
    appState.fetchNotifications(widget.user.email);
    appState.fetchsouhaitList(widget.user.email);

    pages = [];

    // Delay the widget creation until data is fetched (Optional, based on use case)
    Future.delayed(Duration.zero, () {
      setState(() {
        // Ensure the pages are initialized after data fetch
        pages = [
          NotificationPage(userEmail: widget.user.email),
          // NotificationScreen(),
          AcceuilPage(
            userEmail: widget.user.email,
            userName: widget.user.displayName,
            userProfiles: widget.user.avatar ?? '',
          ),
          SouhaitListPage(email: widget.user.email),
        ];
      });
    });
  }


  void navigateBar(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _signOut(BuildContext context) async {
    // Perform sign out logic here, such as calling the sign-out method from AuthRepository
    // await widget._authRepository.signOut();
    // Redirect to LoginPage after successful sign-out
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    print("Unread Count: ${appState.unreadCount}");
    print("Souhait Count: ${appState.souhaitCount}");

    if (pages.isEmpty) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xff5ca786))), // Show loading indicator while the pages are initializing
      );
    }

    // return Scaffold(
    //   resizeToAvoidBottomInset: true,
    //   body: pages[_selectedIndex], // Display the selected page
    //   bottomNavigationBar: Consumer<AppState>(
    //     builder: (context, appState, child) {
    //       return Container(
    //         decoration: BoxDecoration(
    //           color: Colors.white,
    //           borderRadius: BorderRadius.only(
    //             topLeft: Radius.circular(16.0),
    //             topRight: Radius.circular(16.0),
    //           ),
    //           boxShadow: [
    //             BoxShadow(
    //               color: Colors.black26,
    //               blurRadius: 8.0,
    //               spreadRadius: 2.0,
    //             ),
    //           ],
    //         ),
    //         child: BottomNavigationBar(
    //           currentIndex: _selectedIndex, // Current selected index
    //           onTap: navigateBar, // Update the selected index when an item is tapped
    //           selectedItemColor: Color(0xff198754), // Set the selected item's color
    //           unselectedItemColor: Colors.grey, // Set the unselected item's color
    //           items: [
    //             BottomNavigationBarItem(
    //               icon: Badge(
    //                 backgroundColor: Colors.black,
    //                 label: Text('${appState.unreadCount}'),
    //                 child: Icon(Icons.notifications_active_outlined),
    //               ),
    //               label: 'Notifications',
    //             ),
    //             BottomNavigationBarItem(
    //               icon: Icon(Icons.shopping_basket_outlined),
    //               label: 'Boutique',
    //             ),
    //             BottomNavigationBarItem(
    //               icon: Badge(
    //                 backgroundColor: Colors.black,
    //                 label: Text('${appState.souhaitCount}'),
    //                 child: Icon(Icons.favorite_border_outlined),
    //               ),
    //               label: 'Souhaits',
    //             ),
    //           ],
    //         ),
    //       );
    //     },
    //   ),
    // );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        height: 55,
        buttonBackgroundColor: Color(0xff198754),
        backgroundColor: Colors.white,
        index: _selectedIndex,
        onTap: navigateBar,
        items: [
          Badge(
            backgroundColor: Colors.black,
            label: Text('${appState.unreadCount}'),
            child: Icon(
              Icons.notifications_active_outlined,
              color: _selectedIndex == 0 ? Colors.white : Colors.black, // Change icon color based on selection
            ),
          ),
          Icon(
            Icons.home,
            color: _selectedIndex == 1 ? Colors.white : Colors.black, // Change icon color based on selection
          ),
          Badge(
            backgroundColor: Colors.black,
            label: Text('${appState.souhaitCount}'),
            child: Icon(
              Icons.favorite_border_outlined,
              color: _selectedIndex == 2 ? Colors.white : Colors.black, // Change icon color based on selection
            ),
          ),
        ],
      ),

    );
  }

}
