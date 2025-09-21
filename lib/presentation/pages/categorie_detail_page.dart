import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../../data/models/categorie.dart';
import '../../data/repositories/article_repository.dart';
import '../utils/articlestext_styles.dart';
import 'detail_page.dart';
import 'article_card_widget.dart'; // Import the ArticleCardWidget

class CategorieDetailPagePage extends StatefulWidget {
  final Categorie category;
  final String userEmail;

  const CategorieDetailPagePage({required this.category, required this.userEmail, Key? key}) : super(key: key);

  @override
  _CategorieDetailPageState createState() => _CategorieDetailPageState();
}

class _CategorieDetailPageState extends State<CategorieDetailPagePage> {
  final ArticleRepository _articleRepository = ArticleRepository();
  late Future<List<Article>> _articles;
  TextEditingController _searchController = TextEditingController();
  List<Article> _filteredArticles = [];
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _articles = _articleRepository.getArticlesByCategorieId(idCat: widget.category.id);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  List<Article> _filterArticles(List<Article> articles) {
    return articles.where((article) {
      return article.titre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          article.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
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
        title: Center(child: Text('${widget.category.titre.toUpperCase()}', style: ArticlestextStyles.titre)),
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
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            // Search bar
            TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {
                  _searchQuery = _searchController.text;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher par titre ou description...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                fillColor: Color(0xff19875414), // Set the background color here
                filled: true, // Ensures the background color is applied
              ),
            ),

            const SizedBox(height: 20),
            // FutureBuilder to fetch and display articles
            FutureBuilder<List<Article>>(
              future: _articles,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Aucun article trouvé.'));
                }

                List<Article> articles = snapshot.data!;
                List<Article> filteredArticles = _filterArticles(articles);

                if (filteredArticles.isEmpty) {
                  return const Center(child: Text('Aucun article ne correspond à votre recherche.'));
                }

                // Display filtered articles in a GridView
                return Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 articles per row
                      crossAxisSpacing: 0.25,
                      mainAxisSpacing: 0.5,
                      childAspectRatio: 0.7, // Adjust aspect ratio for proper layout
                    ),
                    itemCount: filteredArticles.length,
                    itemBuilder: (context, index) {
                      final article = filteredArticles[index];
                      return ArticleCardWidget(
                        imageUrl: article.images.i1,
                        title: article.titre,
                        category: article.cat,
                        price: article.prixC.toStringAsFixed(0),
                        onDetailsPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailsPage(
                                article: article,
                                userEmail: widget.userEmail,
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
      ),
    );
  }
}
