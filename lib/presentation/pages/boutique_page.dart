import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../../data/repositories/article_repository.dart';
import 'detail_page.dart';

class BoutiquePage extends StatefulWidget {
  final ArticleRepository _articleRepository = ArticleRepository();

  BoutiquePage({super.key});

  @override
  _BoutiquePageState createState() => _BoutiquePageState();
}

class _BoutiquePageState extends State<BoutiquePage> {
  List<Article> articles = [];
  String? selectedCategory;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    fetchArticles();
  }

  // Fetch articles based on filters
  Future<void> fetchArticles() async {
    try {

      Map<String, dynamic> filter = {
        'category': selectedCategory,
        'search': searchQuery,
      };

      final fetchedArticles = await widget._articleRepository.getArticles(filtre: filter);

      setState(() {
        articles = fetchedArticles;
      });
    } catch (e) {
      print('Failed to fetch articles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Boutique')),
      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
                fetchArticles();
              },
              decoration: InputDecoration(
                labelText: 'Search Articles',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),

          // Categories Section
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['Vetem', 'Saison', 'Collection'].map((category) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                      });
                      fetchArticles();
                    },
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: selectedCategory == category
                          ? Colors.blue
                          : Colors.grey,
                      child: Text(category[0], style: TextStyle(color: Colors.white, fontSize: 20)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),


          Expanded(
            child: ListView.builder(
              itemCount: articles.length,
              itemBuilder: (context, index) {
                final article = articles[index];
                return ListTile(
                  title: Text(article.titre),
                  subtitle: Text(article.description),
                  onTap: () {
                    // Navigate to article detail page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailsPage(
                          article: article,
                          userEmail: '',  // Pass the user email if needed
                        ),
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
}
