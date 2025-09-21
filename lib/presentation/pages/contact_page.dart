// import 'package:flutter/material.dart';
// import '../../data/models/contact.dart';
// import '../../data/repositories/contact_repository.dart';
//
// class ContactPage extends StatefulWidget {
//   const ContactPage({super.key});
//
//   @override
//   _ContactPageState createState() => _ContactPageState();
// }
//
// class _ContactPageState extends State<ContactPage> {
//   final TextEditingController _messageController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//
//   bool _isSubmitting = false;
//
//
//   void _submitContact() async {
//     if (_formKey.currentState?.validate() ?? false) {
//       setState(() {
//         _isSubmitting = true;
//       });
//
//
//       Contact contact = Contact(
//         id: '',
//         email: 'ogbonnav872@gmail.com',
//         nom: 'John',
//         prenom: 'Doe',
//         message: _messageController.text,
//         navToken: '',
//       );
//
//       try {
//
//         ContactRepository contactRepository = ContactRepository();
//         bool result = await contactRepository.addContact(contact);
//
//         if (result) {
//
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Message envoyé avec succès!')),
//           );
//         } else {
//           // Handle failure
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Échec de l\'envoi du message.')),
//           );
//         }
//       } catch (e) {
//         print('Error: $e');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur lors de l\'envoi du message.')),
//         );
//       } finally {
//         setState(() {
//           _isSubmitting = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Contactez-nous')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // First Row
//             Text(
//               'Nous sommes disponibles pour vous à chaque instant',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 5),
//             Text(
//               'Entrez en contact avec un membre de notre équipe',
//               style: TextStyle(fontSize: 16),
//             ),
//             SizedBox(height: 10),
//
//             // Second Row
//             Text(
//               'Notre équipe est disponible pour répondre à votre préoccupation. '
//                   'Envoyez votre message à cette adresse a6ko@gmail.com ou sur ce numéro +229 90 54...',
//               style: TextStyle(fontSize: 14),
//             ),
//             SizedBox(height: 10),
//
//
//             Card(
//               elevation: 5,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   children: [
//                     Text(
//                       'Quel plaisir de vous revoir. Nous avons hâte de découvrir votre message et de vous apporter notre aide.',
//                       style: TextStyle(fontSize: 16),
//                     ),
//                     SizedBox(height: 2),
//                     Form(
//                       key: _formKey,
//                       child: TextFormField(
//                         controller: _messageController,
//                         maxLines: 5,
//                         decoration: InputDecoration(
//                           labelText: 'Votre message',
//                           border: OutlineInputBorder(),
//                           hintText: 'Écrivez votre message ici...',
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Le message ne peut pas être vide';
//                           }
//                           return null;
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             SizedBox(height: 10),
//
//             // Submit Button
//             _isSubmitting
//                 ? Center(child: CircularProgressIndicator())
//                 : ElevatedButton(
//               onPressed: _submitContact,
//               child: Text('Envoyer'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: Size(double.infinity, 50), backgroundColor: Color(0xFF5CA786),  // Full-width button
//                 padding: EdgeInsets.symmetric(vertical: 16),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Import for jsonDecode
import '../../data/models/contact.dart';
import '../../data/repositories/contact_repository.dart';
import '../utils/articlestext_styles.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  _ContactPageState createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final TextEditingController _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final String _userDataKey = 'user_data';

  bool _isSubmitting = false;

  String _userName = '';
  String _userEmail = '';

  // Fetch the user data from SharedPreferences
  Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String? userDataString = prefs.getString(_userDataKey);

    if (userDataString != null) {
      return jsonDecode(userDataString);  // Decodes to a Map<String, dynamic>
    } else {
      return null;  // Data not found
    }
  }

  // Fetch and set user data when the page is loaded
  void _loadUserData() async {
    Map<String, dynamic>? userData = await getUserData();

    if (userData != null) {
      setState(() {
        _userName = '${userData['prenom']} ${userData['nom']}';  // Assuming the structure of the userData
        _userEmail = userData['email'];  // Assuming the userData contains email
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT, // Show for a short duration
      gravity: ToastGravity.TOP, // Position at the top of the screen
      timeInSecForIosWeb: 1, // Duration for iOS/Web
      backgroundColor: Colors.black.withOpacity(0.7),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  void _submitContact() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isSubmitting = true;
      });

      Contact contact = Contact(
        id: '',
        email: _userEmail,  // Use the email from user data
        nom: _userName.split(' ')[1],  // Extracting last name from userName
        prenom: _userName.split(' ')[0],  // Extracting first name from userName
        message: _messageController.text,
        navToken: '',
      );

      try {
        ContactRepository contactRepository = ContactRepository();
        bool result = await contactRepository.addContact(contact);

        if (result) {
          showToast('Message envoyé avec succès!');

          // Clear the message input field after success
          _messageController.clear();
        } else {
          showToast('Échec de l\'envoi du message.');
        }
      } catch (e) {
        print('Error: $e');
        showToast('Erreur lors de l\'envoi du message.');
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          const SizedBox(width: 5),
          IconButton(
              onPressed: () {},
              icon: Container(
                height: 35,
                width: 35,
              )),
        ],
        title: Center(child: Text('CONTACTEZ-NOUS', style: ArticlestextStyles.titre)),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
                height: 35,
                width: 35,
                decoration: BoxDecoration(
                    color: const Color(0xff198754).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First Row
            Text(
              'Nous sommes disponibles pour vous à chaque instant',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              'Entrez en contact avec un membre de notre équipe',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 10),

            // Second Row
            Text(
              'Notre équipe est disponible pour répondre à votre préoccupation. '
                  'Envoyez votre message à cette adresse hello@a6ko.bj ou sur ce numéro +229 90 54...',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 10),

            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Quel plaisir de vous revoir. Nous avons hâte de découvrir votre message et de vous apporter notre aide.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 2),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Only the message input field now
                          TextFormField(
                            controller: _messageController,
                            maxLines: 5,
                            decoration: InputDecoration(
                              labelText: 'Votre message',
                              labelStyle: TextStyle(color: Color(0xff5ca786)),
                              hintText: 'Écrivez votre message ici...',
                              hintStyle: TextStyle(color: Color(0xff5ca786)),
                              border: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xff5ca786)), // Border color
                                )
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Le message ne peut pas être vide';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),

            // Submit Button
            _isSubmitting
                ? Center(child: CircularProgressIndicator(color: Color(0xff5ca786)))
                : ElevatedButton(
              onPressed: _submitContact,
              child: Text('Envoyer', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50), backgroundColor: Color(0xFF5CA786),  // Full-width button
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
