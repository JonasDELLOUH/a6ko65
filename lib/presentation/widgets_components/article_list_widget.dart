import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../pages/detail_page.dart';

class ArticleListWidget extends StatelessWidget {
  final Future<List<Article>> articlesFuture; // Expecting a Future<List<Article>> to be passed
  final String? userEmail;

  const ArticleListWidget({
    Key? key,
    required this.articlesFuture,  // Expecting the future to be passed here
    required this.userEmail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: articlesFuture ?? Future.value([]),  // Ensure that the future never resolves to null
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        // Ensure that snapshot.data is not null or empty
        final articles = snapshot.data ?? [];

        if (articles.isEmpty) {
          return const Center(child: Text('No articles available.'));
        }

        return Container(
          height: 200,  // Fixed height for the horizontal list
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];

              return Expanded(
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    elevation: 5,
                    child: ListTile(
                      title: Text(article.titre ?? 'No title available'),  // Ensure non-null values
                      subtitle: Text(article.description ?? 'No description available'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailsPage(article: article, userEmail: userEmail!),
                          ),
                        );
                      },
                    ),
                  ),
              );

            },
          ),
        );
      },
    );
  }


}
