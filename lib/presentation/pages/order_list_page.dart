import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/models/panier.dart'; // Assuming Panier is defined here
import '../utils/articlestext_styles.dart';
import '../widgets_components/OrderProgress.dart';
import 'transaction_detail_page.dart'; // Import the TransactionDetailPage

class OrderListPage extends StatefulWidget {
  final String status;
  final List<Panier> paniers;

  OrderListPage({super.key, required this.status, required this.paniers});

  @override
  _OrderListPageState createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  OrderProcessStatus processingStatus = OrderProcessStatus.notDoneYet;
  OrderProcessStatus packedStatus = OrderProcessStatus.notDoneYet;
  OrderProcessStatus shippedStatus = OrderProcessStatus.notDoneYet;
  OrderProcessStatus deliveredStatus = OrderProcessStatus.notDoneYet;
  bool isCanceled = false;

  @override
  void initState() {
    super.initState();
    _updateOrderStatuses();
  }

  void _updateOrderStatuses() {
    if (widget.status == "En attente" || widget.status == 'En cours') {
      processingStatus = OrderProcessStatus.processing;
    }

    if (widget.status == 'Confirmée') {
      processingStatus = OrderProcessStatus.confirmed;
      packedStatus = OrderProcessStatus.prepared;
    }

    if (widget.status == 'En route') {
      processingStatus = OrderProcessStatus.confirmed;
      packedStatus = OrderProcessStatus.prepared;
      shippedStatus = OrderProcessStatus.enRoute;
    }

    if (widget.status == 'Livrée') {
      processingStatus = OrderProcessStatus.confirmed;
      packedStatus = OrderProcessStatus.prepared;
      shippedStatus = OrderProcessStatus.enRoute;
      deliveredStatus = OrderProcessStatus.delivered;
    }

    if (widget.status == 'Annulée') {
      isCanceled = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group paniers by referancePaiementClient
    Map<String, List<Panier>> groupedPaniers = {};

    print(widget.status);

    for (var panier in widget.paniers) {
      final ref = panier.referancePaiementClient ?? 'Unknown';
      final dteTranClient = panier.dteTranClient;

      if (!groupedPaniers.containsKey(ref)) {
        groupedPaniers[ref] = [];
      }
      groupedPaniers[ref]!.add(panier);
    }

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(widget.status, style: ArticlestextStyles.titre)),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
                color: const Color(0xff198754).withOpacity(0.3),
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          ),
        ),
      ),
      body: groupedPaniers.isEmpty // Check if there are any paniers for the status
          ? Center(
        child: Text('No orders available for this status.'),
      )
          : ListView.builder(
        shrinkWrap: true,
        itemCount: groupedPaniers.keys.length, // Number of grouped keys
        itemBuilder: (context, index) {
          final ref = groupedPaniers.keys.elementAt(index);
          final groupPaniers = groupedPaniers[ref]!;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    // Group Header (referancePaiementClient)
                    ListTile(
                      title: Text(
                        'Date paiement: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(groupPaniers.first.dteTranClient!)}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        // Navigate to TransactionDetailPage when tapped
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TransactionDetailPage(
                              panier: groupPaniers.first, // You can send any panier, here it's just the first one
                            ),
                          ),
                        );
                      },
                    ),
                    // OrderProgress and other UI components for this group
                    OrderProgress(
                      orderStatus: OrderProcessStatus.done,
                      processingStatus: processingStatus,
                      packedStatus: packedStatus,
                      shippedStatus: shippedStatus,
                      deliveredStatus: deliveredStatus,
                      isCanceled: isCanceled,
                    ),
                    Column(
                      children: groupPaniers.map((panier) {
                        return Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TransactionDetailPage(
                                        panier: panier, // Send the selected panier to the details page
                                      ),
                                    ),
                                  );
                                },
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundImage: NetworkImage(panier.article.images.i1),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${panier.article.prixC.toStringAsFixed(0)} XOF',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xff198754).withOpacity(0.3),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      panier.article.description,
                                      style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
