import 'package:flutter/material.dart';

import '../../data/models/categorie.dart';
import '../../data/repositories/categorie_repository.dart';
import '../pages/categorie_detail_page.dart';

class CategorieWidget extends StatefulWidget {
  final String userEmail;

  const CategorieWidget({Key? key, required this.userEmail}) : super(key: key);

  @override
  _CategorieWidgetState createState() => _CategorieWidgetState();
}

class _CategorieWidgetState extends State<CategorieWidget> {
  final CategorieRepository _categorieRepository = CategorieRepository();
  late Future<List<Categorie>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = _categorieRepository.getCategories();  // Fetch categories
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catégorie',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Gilroy-Black'),
          ),
          const SizedBox(height: 10),

          FutureBuilder<List<Categorie>>(
            future: _categories,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
              }

              // if (snapshot.hasError) {
              //   return Center(child: Text('Error: ${snapshot.error}'));
              // }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red, size: 40),
                      SizedBox(height: 10),
                      Text(
                        'Echec de chargement des catégories.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _categories = _categorieRepository.getCategories();  // Retry the request
                          });
                        },
                        child: Text('Recharger'),
                      ),
                    ],
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('Aucune catégorie trouvé.'));
              }

              List<Categorie> categories = [Categorie(titre: 'Tous', id: '')] + snapshot.data!;

              return SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CategorieDetailPagePage( category: category, userEmail: widget.userEmail),
                              ),
                            );
                          },
                        child: Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            border: category.titre == 'Tous'
                                ? null // No border when 'Tous'
                                : Border.all(color: Colors.grey, width: 0.5), // Border when not 'Tous'
                            borderRadius: BorderRadius.circular(30),
                            color: category.titre == 'Tous'
                                ? Color(0xff198754).withOpacity(0.3) // Background color when 'Tous'
                                : Colors.white, // Background color when not 'Tous'
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                category.titre,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: category.titre == 'Tous' ? Colors.white : Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );

  }
}

