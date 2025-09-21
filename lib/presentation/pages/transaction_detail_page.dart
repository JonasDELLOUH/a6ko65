import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/panier.dart'; // Assuming Panier and other necessary models are imported
import '../utils/articlestext_styles.dart'; // Assuming ArticlestextStyles is imported

class TransactionDetailPage extends StatelessWidget {
  final Panier panier;

  const TransactionDetailPage({super.key, required this.panier});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('DETAIL DE LA COMMANDE', style: ArticlestextStyles.titre)),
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
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            // Order Information
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    Text('Date ajout panier: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(panier.dte)}', style: TextStyle(fontSize: 14)),
                    SizedBox(height: 8),
                    Text('Couleur: ${panier.couleur}', style: TextStyle(fontSize: 14)),
                    SizedBox(height: 8),
                    Text('Quantité: ${panier.qte}', style: TextStyle(fontSize: 14)),
                    SizedBox(height: 8),
                    Text('Taille: ${panier.taille}', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            // Article Details
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Article Image
                    Image.network(
                      panier.article.images.i1,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                                : null,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xff5ca786)),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 8),
                    // Article Title and Price
                    Text(
                      panier.article.titre,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${panier.article.prixC} XOF',
                      style: TextStyle(fontSize: 16, color: Colors.green),
                    ),
                    SizedBox(height: 8),
                    // Article Description
                    Text(
                      panier.article.description,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
