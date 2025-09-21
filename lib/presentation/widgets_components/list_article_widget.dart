import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/models/article.dart';
import '../../data/repositories/article_repository.dart';
import '../pages/detail_page.dart';
import 'article_card.dart';

class ListArticleWidget extends StatefulWidget {
  final String userEmail;

  const ListArticleWidget({
    super.key,
    required this.userEmail,
  });

  @override
  _ListArticleWidgetState createState() => _ListArticleWidgetState();
}

class _ListArticleWidgetState extends State<ListArticleWidget> {
  late Future<List<Article>> _articles;

  @override
  void initState() {
    super.initState();
    // Directly assign the Future returned by getArticles()
    _articles = ArticleRepository().getArticles();
  }

  // Method to reload articles
  void _reloadArticles() {
    setState(() {
      _articles = ArticleRepository().getArticles();
    });
  }

  // Helper method to display images with caching
  Widget _buildArticleImage(Article article) {
    // Choose the first available image for display
    String imageUrl = article.images.i1 ??
        article.images.i2 ??
        article.images.i3 ??
        article.images.v1 ??
        '';

    return imageUrl.isNotEmpty
        ? CachedNetworkImage(
      imageUrl: imageUrl,
      placeholder: (context, url) =>
          CircularProgressIndicator(),
      errorWidget: (context, url, error) =>
          Icon(Icons.error),
    )
        : Icon(Icons.image_not_supported);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: _articles,
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: Color(0xff5ca786),
            ),
          );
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
                  'Echec de chargement des articles.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _reloadArticles,
                  child: Text('Recharger'),
                ),
              ],
            ),
          );
        }

        // No Data Handling
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('Aucun article disponible.'));
        }

        final articles = snapshot.data!;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: articles.map((article) {
              return ArticleCard(
                article: article,
                userEmail: widget.userEmail,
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
            }).toList(),
          ),
        );
      },
    );
  }
}
