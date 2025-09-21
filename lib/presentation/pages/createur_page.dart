import 'dart:convert';

import 'package:flutter/material.dart';
import '../../data/models/createur.dart';
import '../../domain/entities/createur_model.dart';
import '../../data/repositories/createur_repository.dart';
import '../utils/articlestext_styles.dart';
import 'createur_detail_page.dart';

class CreateursList extends StatefulWidget {
  final String userEmail;
  const CreateursList({super.key, required this.userEmail});

  @override
  State<CreateursList> createState() => _CreateursListState();
}

class _CreateursListState extends State<CreateursList> {
  final TextEditingController _searchController = TextEditingController();
  List<Createur> _searchResults = [];
  bool _isLoading = false;
  final CreateurRepository _createurRepository = CreateurRepository();
  late Future<List<Createur>> _createurs;

  @override
  void initState() {
    super.initState();
    _createurs = _createurRepository.getCreateur();
  }

  void _performSearch(List<Createur> createurs) {
    if (_searchController.text.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _searchResults = createurs.where((createur) =>
      createur.entreprise.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          createur.pays.toLowerCase().contains(_searchController.text.toLowerCase())
      ).toList();
    });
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
        title: Center(child: Text('CREATEURS', style: ArticlestextStyles.titre)),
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
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) {
                      _createurs.then((createurs) {
                        _performSearch(createurs);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Rechercher...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      fillColor: Color(0xffF2F2F7),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Createur>>(
              future: _createurs,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Aucun créateur trouvé'));
                }

                final createurs = snapshot.data!;
                final displayResults = _searchController.text.isEmpty ? createurs : _searchResults;

                // Show "Aucun créateur trouvé" only if the search returns no matching results
                if (_searchController.text.isNotEmpty && displayResults.isEmpty) {
                  return const Center(child: Text('Aucun créateur trouvé'));
                }

                return ListView.builder(
                  itemCount: displayResults.length,
                  itemBuilder: (context, index) {
                    final createur = displayResults[index];
                    return Card(
                      color: Color(0xffF2F2F7),
                      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      elevation: 4,
                      child: ListTile(
                        title: Text(createur.entreprise, style: TextStyle(fontWeight: FontWeight.w500),),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Adresse: ${createur.adresse}"),
                            // Text("Téléphone: ${createur.tel.toString()}"),
                            Text("Pays: ${createur.pays}"),
                            // Text(createur.email),
                          ],
                        ),
                        leading: createur.logo.isNotEmpty
                            ? CircleAvatar(
                          backgroundImage: NetworkImage(createur.logo),
                          radius: 30,
                        )
                            : const CircleAvatar(
                          child: Icon(Icons.account_circle, size: 50),
                          radius: 20,
                        ),
                        onTap: () {
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(content: Text('Créateur sélectionné : ${createur.entreprise}')),
                          // );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateurDetailPage(
                                createur: createurs[index],
                                userEmail: widget.userEmail,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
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
