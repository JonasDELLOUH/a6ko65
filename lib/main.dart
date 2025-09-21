// import 'package:a6ko/presentation/pages/login_page.dart';
// import 'package:a6ko/presentation/pages/splash_screen.dart';
// import 'package:a6ko/state/app_state.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => AppState(),  // Provide your AppState globally
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         home: const SplashScreen(),
//         routes: {
//           '/loginpage': (context) => const LoginPage(),
//         },
//       ),
//     );
//   }
// }
import 'package:a6ko/presentation/pages/login_page.dart';
import 'package:a6ko/presentation/pages/splash_screen.dart';
import 'package:a6ko/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Request permissions for Firebase Messaging
  await FirebaseMessaging.instance.requestPermission();

  // Get the FCM device token when the app starts
  _getFCMToken();

  runApp(const MyApp());
}    

void _getFCMToken() async {
  String? fcmToken = await FirebaseMessaging.instance.getToken();

  if (fcmToken != null) {
    print("FCM Device Token: $fcmToken");
    // You can store this token on your server or use it for push notifications
  } else {
    print("Failed to get FCM token");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(), // Provide your AppState globally
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        routes: {
          '/loginpage': (context) => const LoginPage(),
        },
      ),
    );
  }
}
