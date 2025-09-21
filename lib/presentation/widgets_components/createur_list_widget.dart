import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../../data/models/createur.dart';
import '../../data/repositories/article_repository.dart';
import '../../data/repositories/createur_repository.dart';
import '../pages/createur_detail_page.dart';
import '../pages/createur_page.dart';
import '../widgets_components/createurs_widgets.dart';


class CreateurListWidget extends StatefulWidget {
  final String userEmail;
  const CreateurListWidget({Key? key, required this.userEmail}) : super(key: key);

  @override
  _CreateurListWidgetState createState() => _CreateurListWidgetState();
}

class _CreateurListWidgetState extends State<CreateurListWidget> {
  final CreateurRepository _createurRepository = CreateurRepository();
  final ArticleRepository _articleByCreateurRepository = ArticleRepository();
  late Future<List<Createur>> _createurs;

  @override
  void initState() {
    super.initState();
    _createurs = _createurRepository.getCreateur();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Nos créateurs",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Gilroy-Black'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateursList(userEmail: widget.userEmail),
                    ),
                  );
                },
                child: Text("Voir plus", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Gilroy-Black')),
              ),
            ],
          ),
          FutureBuilder<List<Createur>>(
            future: _createurs,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
              }

              // Error Handling
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red, size: 40),
                      SizedBox(height: 10),
                      Text(
                        'Echec de chargement des créateurs.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _createurs = _createurRepository.getCreateur();  // Retry the request
                          });
                        },
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              // No Data Handling
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('Aucun créateur trouvé.'));
              }

              final createurs = snapshot.data!;

              return SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: createurs.length,
                  itemBuilder: (context, index) {
                    return CreateurWidget(
                      createur: createurs[index],
                      mode: CreateurDisplayMode.compact,
                      onTap: () async {
                        // ScaffoldMessenger.of(context).showSnackBar(
                        //     SnackBar(content: Text('Créateur ${createurs[index].entreprise} sélectionné'))
                        // );

                        // Fetch articles when creator is tapped
                        // List<Article> articles = await _articleByCreateurRepository.getArticlesByCreateurId(
                        //   idCreateur: createurs[index].email,
                        // );

                        // Navigate to a new page to show articles (example)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateurDetailPage(
                                createur: createurs[index],
                                userEmail: widget.userEmail
                            ),
                          ),
                        );
                      },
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