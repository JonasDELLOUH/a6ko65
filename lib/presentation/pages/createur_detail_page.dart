import 'dart:convert';

import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import '../../data/models/createur.dart';
import '../../data/repositories/article_repository.dart';
import '../utils/articlestext_styles.dart';
import '../widgets_components/article_list_widget.dart';
import 'detail_page.dart';

class CreateurDetailPage extends StatefulWidget {
  final Createur createur;
  final String userEmail;

  const CreateurDetailPage({
    Key? key,
    required this.createur,
    required this.userEmail,
  }) : super(key: key);

  @override
  _CreateurDetailPageState createState() => _CreateurDetailPageState();
}

class _CreateurDetailPageState extends State<CreateurDetailPage> {
  int _selectedCategoryIndex = 0;

  // Fetch all articles by the creator, optionally filtered by category
  Future<List<Article>> _fetchArticlesByCreateur() async {
    final articleRepository = ArticleRepository();
    final articles = await articleRepository.getArticlesByCreateurId(idCreateur: widget.createur.email);

    // Filter articles based on the selected category index
    if (_selectedCategoryIndex == 0) {
      // "Cloths" category (assuming "cloth" category for index 0)
      return articles.where((article) => article.cat == 'Vêtements').toList();
    } else if (_selectedCategoryIndex == 1) {
      // "Bags" category (assuming "bag" category for index 1)
      return articles.where((article) => article.cat == 'Accessoires').toList();
    } else {
      // Show all articles if no category is selected (or default)
      return articles;
    }
  }

  // Fetch total number of articles across all categories (uncategorized)
  Future<int> _fetchTotalArticlesCount() async {
    final articleRepository = ArticleRepository();
    final articles = await articleRepository.getArticlesByCreateurId(idCreateur: widget.createur.email);
    return articles.length; // Total number of articles for the creator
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
        title: Center(child: Text('CREATEUR ${widget.createur.entreprise.toUpperCase()}', style: ArticlestextStyles.titre)),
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
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(widget.createur.logo),
                        fit: BoxFit.cover,
                      ),
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: widget.createur.logo.isEmpty
                        ? const Icon(Icons.account_circle, size: 60, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.createur.entreprise,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        // Text(
                        //   widget.createur.email,
                        //   style: const TextStyle(fontSize: 16),
                        // ),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 3),
                          decoration: BoxDecoration(
                            color: Color(0xffD9D9D9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.createur.pays,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Stats card
              Container(
                decoration: BoxDecoration(
                  color: Color(0xffD9D9D9),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: Color(0xffD0C6C6)),
                ),
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FutureBuilder<int>(
                      future: _fetchTotalArticlesCount(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const CircularProgressIndicator(color: Color(0xff5ca786));
                        }

                        if (snapshot.hasError) {
                          return const Text('0');
                        }

                        final totalArticles = snapshot.data ?? 0;
                        return _buildStatsColumn('Articles', totalArticles.toString());
                      },
                    ),
                    _buildStatsColumn('Clients', '0'),
                    _buildStatsColumn('Livrés', '0'),
                    _buildStatsColumn('Total Commande', '0'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Portfolio section
              Text(
                'Portfolio',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Card with Navbar and Grid
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                color: Color(0xffD9D9D9),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Navbar inside the Card
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        color: Color(0xffD9D9D9),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildNavbarItem('assets/images/cloths.png', 0),
                            _buildNavbarItem('assets/images/bag.png', 1),
                          ],
                        ),
                      ),

                      // Grid of Articles inside the Card
                      FutureBuilder<List<Article>>(
                        future: _fetchArticlesByCreateur(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator(color: Color(0xff5ca786)));
                          }

                          if (snapshot.hasError) {
                            return Center(child: Text('Erreur: ${snapshot.error}'));
                          }

                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return const Center(child: Text('Aucun article trouvé.'));
                          }

                          final articles = snapshot.data!;
                          return GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.55,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: articles.length,
                            itemBuilder: (context, index) {
                              final article = articles[index];
                              return GestureDetector(
                                onTap: () {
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
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: NetworkImage(article.images.i1),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavbarItem(String imagePath, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryIndex = index;
        });
      },
      child: Column(
        children: [
          Image.asset(
            imagePath,
            width: 30,
            height: 30,
            color: _selectedCategoryIndex == index ? Colors.green : null,
          ),
          if (_selectedCategoryIndex == index)
            Container(
              margin: const EdgeInsets.only(top: 5),
              height: 2,
              width: 20,
              color: Colors.green,
            ),
        ],
      ),
    );
  }

  Widget _buildStatsColumn(String title, String value) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xff198754).withOpacity(0.3),
        borderRadius: BorderRadius.circular(50),
      ),
      padding: const EdgeInsets.all(8),
      width: 70,
      height: 70,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
