import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../pages/panier_page.dart';

class PanierAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String userEmail; // Add email to pass to the PanierPage

  const PanierAppbar({super.key, required this.userEmail});

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  _showPanier(BuildContext context) {
    Navigator.of(context).push(_createRoute());
  }

  Route _createRoute() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => PanierPage(userEmail: userEmail),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return AppBar(
      leading: IconButton(
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
        icon: Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
            color: Color(0xff198754).withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.menu_outlined),
        ),
      ),
      // Center widget to display an image in the middle of the AppBar
      title: Center(
        child: Image.asset(
          'assets/images/a6ko1.png',  // Replace with your actual image path
          height: 30,  // Set the height to fit in the AppBar
          width: 60,   // Adjust width as needed
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () => _showPanier(context),  // Your callback here
          child: Padding(
            padding: EdgeInsets.only(right: 8.0),  // Add small padding to push it left
            child: Badge(
              backgroundColor: Colors.black,
              label: Text('${appState.panierCount}'),
              child: Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                  color: Color(0xff198754).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
