import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../data/repositories/panier_repository.dart';
import '../../data/models/panier.dart';

import '../utils/articlestext_styles.dart';
import 'order_list_page.dart';

class VentStatsPage extends StatefulWidget {
  final String email;
  const VentStatsPage({super.key, required this.email});

  @override
  State<VentStatsPage> createState() => _VentStatsPageState();
}

class _VentStatsPageState extends State<VentStatsPage> {
  final PanierRepository _panierRepository = PanierRepository();
  List<Panier> _panierList = [];
  bool _isLoading = false;
  bool _hasError = false;
  Map<String, List<Panier>> _groupedPaniers = {};

  @override
  void initState() {
    super.initState();
    _loadPaniers();
  }

  Future<void> _loadPaniers() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Fetch panier items from the repository
      List<Panier> panierList = await _panierRepository.getTransactionPanierItems(widget.email);

      _groupedPaniers = _groupPaniersByTrackingStatus(panierList);

      setState(() {
        _panierList = panierList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Failed to load paniers. Please try again.')),
      // );
    }
  }

  // Group paniers by tracking status
  Map<String, List<Panier>> _groupPaniersByTrackingStatus(List<Panier> paniers) {
    Map<String, List<Panier>> grouped = {};
    for (var panier in paniers) {
      if (panier.referancePaiementClient != null) {
        String status = _getTrackingStatus(panier);
        if (!grouped.containsKey(status)) {
          grouped[status] = [];
        }
        grouped[status]?.add(panier);
      }
    }
    print(grouped);
    return grouped;
  }

  String _getTrackingStatus(Panier panier) {
    if (panier.traking.confirmationCrealteur == "true") {
      print(panier.article.titre);
      if (panier.traking.commandeTermine == "true") {
        print(panier.article.titre);
        if (panier.traking.enroute == "true") {
          print(panier.article.titre);
          if (panier.traking.livrer == "true") {
            return "Livrée"; // If livrer is true
          }
          return "En route"; // If enroute is true, but livrer is false
        }
        return "Confirmée"; // If commandeTermine is true, but enroute is false
      }
      return "En cours"; // If confirmationCrealteur is true, but commandeTermine is false
    } else {
      return "En attente"; // If confirmationCrealteur is false
    }
  }


  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT, // Show for a short duration
      gravity: ToastGravity.TOP, // Position at the top of the screen
      timeInSecForIosWeb: 1, // Duration for iOS/Web
      backgroundColor: Colors.black.withOpacity(0.7),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  // Show the list of items for a selected order status
  void _onStatusTap(String status) {
    // Get the list of paniers for the selected status
    List<Panier>? paniers = _groupedPaniers[status];

    // If there are no paniers, show an alert and do not redirect
    if (paniers == null || paniers.isEmpty) {

      showToast('Aucune commande disponible pour $status.');
      // Show a SnackBar or AlertDialog
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('No items available for $status.'),
      //     duration: const Duration(seconds: 2),
      //   ),
      // );
    } else {
      // If there are paniers, navigate to the next screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderListPage(
            status: status,
            paniers: paniers,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text("MON HISTORIQUE", style: ArticlestextStyles.titre)),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xff198754)))
          : _hasError
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: Colors.red, size: 40),
            SizedBox(height: 10),
            const Text(
              'Erreur de chargement des données.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _loadPaniers, // Disable while loading
              child: _isLoading
                  ? const CircularProgressIndicator(color: Color(0xff5ca786))
                  : const Text('Recharger'),
            ),
          ],
        ),
      )
          : ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: const Text(
              "Commandes",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          // Display order status groups (e.g., En cours, En route, etc.)
          _buildOrderMenuItem("En attente", Icons.mode_standby, _groupedPaniers["En attente"], () => _onStatusTap("En attente")),
          _buildOrderMenuItem("En cours", Icons.pending, _groupedPaniers["Préparée"], () => _onStatusTap("Préparée")),
          _buildOrderMenuItem("Confirmée", Icons.done_all, _groupedPaniers["Confirmée"], () => _onStatusTap("Confirmée")),
          _buildOrderMenuItem("En route", Icons.directions_car, _groupedPaniers["En route"], () => _onStatusTap("En route")),
          _buildOrderMenuItem("Livrée", Icons.house, _groupedPaniers["Livrée"], () => _onStatusTap("Livrée")),
        ],
      ),
    );
  }

  Widget _buildOrderMenuItem(String text, IconData icon, List<Panier>? paniers, VoidCallback press) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ListTile(
        onTap: press,
        leading: Icon(
          icon,
          size: 24,
        ),
        title: Text(
          text,
          style: const TextStyle(fontSize: 14, height: 1),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (paniers != null)
              Badge(count: paniers.length),
            const Icon(
              Icons.arrow_forward_ios,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class Badge extends StatelessWidget {
  final int count;

  const Badge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
      decoration: BoxDecoration(
        color: Color(0xff198754).withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "$count",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
