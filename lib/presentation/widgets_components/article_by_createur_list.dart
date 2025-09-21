import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../pages/detail_page.dart';

class ArticlesPage extends StatelessWidget {
  final List<Article> articles;
  final String email; // Add userEmail as a parameter

  const ArticlesPage({Key? key, required this.articles, required this.email}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Articles'),
        ),
        body: const Center(child: Text('No articles available.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Articles'),
      ),
      body: ListView.builder(
        itemCount: articles.length,
        itemBuilder: (context, index) {
          final article = articles[index];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            elevation: 5,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundImage: NetworkImage(article.images.i1), // Assuming your article has an image URL
                radius: 30, // Adjust size as needed
              ),
              title: Text(article.titre),
              subtitle: Text(article.description),
              onTap: () {
                // Navigate to the DetailsPage with the article and user email
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailsPage(
                      article: article,
                      userEmail: email,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
