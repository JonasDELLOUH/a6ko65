// import 'dart:io'; // For handling FileImage
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../data/models/user.dart';
// import '../../data/repositories/user_repository.dart';
// import '../utils/articlestext_styles.dart';
//
// class EditProfilePage extends StatefulWidget {
//   final String userEmail;
//   final String initialNom;
//   final String initialPrenom;
//   final String initialImage;
//
//   const EditProfilePage({
//     super.key,
//     required this.userEmail,
//     required this.initialNom,
//     required this.initialPrenom,
//     required this.initialImage
//   });
//
//   @override
//   _EditProfilePageState createState() => _EditProfilePageState();
// }
//
// class _EditProfilePageState extends State<EditProfilePage> {
//   final _formKey = GlobalKey<FormState>();
//   final _nomController = TextEditingController();
//   final _prenomController = TextEditingController();
//   String _image = '';
//   final _imagePicker = ImagePicker();
//   final UserRepository _userRepository = UserRepository();
//
//   @override
//   void initState() {
//     super.initState();
//     // Set the initial values in the text fields and image
//     _nomController.text = widget.initialNom;
//     _prenomController.text = widget.initialPrenom;
//     _image = widget.initialImage;
//   }
//
//   // Method to pick an image
//   Future<void> _pickImage() async {
//     final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
//
//     if (pickedFile != null) {
//       setState(() {
//         _image = pickedFile.path;
//       });
//     }
//   }
//
//   void showToast(String message) {
//     Fluttertoast.showToast(
//       msg: message,
//       toastLength: Toast.LENGTH_SHORT, // Show for a short duration
//       gravity: ToastGravity.TOP, // Position at the top of the screen
//       timeInSecForIosWeb: 1, // Duration for iOS/Web
//       backgroundColor: Colors.black.withOpacity(0.7),
//       textColor: Colors.white,
//       fontSize: 16.0,
//     );
//   }
//
//   Future<void> _updateProfile() async {
//     if (_formKey.currentState?.validate() ?? false) {
//       try {
//         print('Updating profile...');
//         String nom = _nomController.text;
//         String prenom = _prenomController.text;
//
//         // Create a map for the update data
//         Map<String, dynamic> updateData = {
//           'nom': nom,
//           'prenom': prenom,
//           'image': _image,
//         };
//
//         print('Update Data: $updateData');
//
//         var response = await _userRepository.updateUser(
//           email: widget.userEmail,
//           updateData: updateData,
//         );
//
//         print('Response: $response');
//
//         if (response['success']) {
//           print('Profile updated successfully!');
//           showToast('Profil mis à jour avec succès!');
//           // Navigator.pop(context);
//           Navigator.pop(context);
//         } else {
//           showToast('Echec de mise à jour du profil!');
//           // AlertDialog(content: Text("Echec de mise à jour du profil!"),);
//         }
//       } catch (e) {
//         print('Error updating profile: $e');
//         showToast('Echec de mise à jour du profil!');
//         // AlertDialog(content: Text("Echec de mise à jour du profil!"),);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Center(child: Text('EDITER VOTRE PROFIL', style: ArticlestextStyles.titre)),
//         leading: IconButton(
//             onPressed: () => Navigator.pop(context),
//             icon: Container(
//                 height: 35,
//                 width: 35,
//                 decoration: BoxDecoration(
//                     color: const Color(0xff198754).withOpacity(0.3),
//                     borderRadius: BorderRadius.circular(10)),
//                 child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               children: [
//
//                 GestureDetector(
//                   onTap: _pickImage,
//                   child: _image.isEmpty
//                       ? CircleAvatar(radius: 50, backgroundColor: Colors.grey)
//                       : CircleAvatar(radius: 50, backgroundImage: FileImage(File(_image))),
//                 ),
//                 SizedBox(height: 20),
//
//                 // Name input
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextFormField(
//                     controller: _nomController,
//                     decoration: InputDecoration(
//                         labelText: 'Nom',
//                         border: OutlineInputBorder(),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre nom';
//                       }
//                       return null; // Return null if the value is valid
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextFormField(
//                     controller: _prenomController,
//                     decoration: InputDecoration(
//                         labelText: 'Prénom',
//                         border: OutlineInputBorder(),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre prénom';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 SizedBox(height: 20),
//
//                 // Save button
//                 ElevatedButton(
//                   onPressed: _updateProfile,
//                   child: Text('Enregistrer', style: TextStyle(color: Color(0xff198754))),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:io'; // For handling FileImage
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/user.dart';
import '../../data/repositories/user_repository.dart';
import '../utils/articlestext_styles.dart';

class EditProfilePage extends StatefulWidget {
  final String userEmail;
  final String initialNom;
  final String initialPrenom;
  final String initialImage;

  const EditProfilePage({
    super.key,
    required this.userEmail,
    required this.initialNom,
    required this.initialPrenom,
    required this.initialImage
  });

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  String _image = '';
  final _imagePicker = ImagePicker();
  final UserRepository _userRepository = UserRepository();

  @override
  void initState() {
    super.initState();
    // Set the initial values in the text fields and image
    _nomController.text = widget.initialNom;
    _prenomController.text = widget.initialPrenom;
    _image = widget.initialImage;
  }

  // Method to pick an image
  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = pickedFile.path;
      });
    }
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

  Future<void> _updateProfile() async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        print('Updating profile...');
        String nom = _nomController.text;
        String prenom = _prenomController.text;

        // Create a map for the update data
        Map<String, dynamic> updateData = {
          'nom': nom,
          'prenom': prenom,
          'image': _image,
        };

        print('Update Data: $updateData');

        var response = await _userRepository.updateUser(
          email: widget.userEmail,
          updateData: updateData,
        );

        print('Response: $response');

        if (response['success']) {
          print('Profile updated successfully!');
          showToast('Profil mis à jour avec succès!');
          Navigator.pop(context);
        } else {
          showToast('Echec de mise à jour du profil!');
        }
      } catch (e) {
        print('Error updating profile: $e');
        showToast('Echec de mise à jour du profil!');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('EDITER VOTRE PROFIL', style: ArticlestextStyles.titre)),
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [

                GestureDetector(
                  onTap: _pickImage,
                  child: _image.isEmpty
                      ? CircleAvatar(radius: 50, backgroundColor: Colors.grey)
                      : _image.startsWith('http') // Check if it's a URL
                      ? CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(_image), // Network image if URL
                  )
                      : CircleAvatar(
                    radius: 50,
                    backgroundImage: FileImage(File(_image)), // Local image if file
                  ),
                ),
                SizedBox(height: 20),

                // Name input
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    controller: _nomController,
                    decoration: InputDecoration(
                      labelText: 'Nom',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre nom';
                      }
                      return null; // Return null if the value is valid
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    controller: _prenomController,
                    decoration: InputDecoration(
                      labelText: 'Prénom',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre prénom';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 20),

                // Save button
                ElevatedButton(
                  onPressed: _updateProfile,
                  child: Text('Enregistrer', style: TextStyle(color: Color(0xff198754))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
