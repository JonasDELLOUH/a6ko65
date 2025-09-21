import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();

  // Données statiques pour la démonstration
  final List<Map<String, dynamic>> _mockResults = [
    {
      'image': 'assets/images/chemise1.jpg',
      'titre': 'Chemise Homme',
      'description': 'Chemise en coton de haute qualité',
      'genre': 'Homme'
    },
    {
      'image': 'assets/images/complet.jpg',
      'titre': 'Complet Short',
      'description': 'Ensemble élégant pour homme',
      'genre': 'Homme'
    },
    {
      'image': 'assets/images/chemise3.jpg',
      'titre': 'Chemise HWEGBE',
      'description': 'Chemise traditionnelle',
      'genre': 'Unisexe'
    },
    {
      'image': 'assets/images/chemise4.jpg',
      'titre': 'Chemise GUEZO',
      'description': 'Style moderne africain',
      'genre': 'Homme'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recherche d\'articles'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un article...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // Liste des résultats
          Expanded(
            child: ListView.builder(
              itemCount: _mockResults.length,
              padding: EdgeInsets.all(8.0),
              itemBuilder: (context, index) {
                final article = _mockResults[index];
                return Card(
                  elevation: 2,
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: ListTile(
                    leading: Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: AssetImage(article['image']),
                        ),
                      ),
                    ),
                    title: Text(
                      article['titre'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(article['description']),
                    trailing: Chip(
                      label: Text(
                        article['genre'],
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
