import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/article.dart';
import '../../data/models/user.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/reaload_transaction.dart';
import '../../data/repositories/user_repository.dart';
import '../../state/app_state.dart';
import '../widgets_components/categorie_widget.dart';
import '../widgets_components/costum_drawer.dart';
import '../widgets_components/createur_list_widget.dart';
import '../widgets_components/list_article_widget.dart';
import '../widgets_components/panier_appbar.dart';

class AcceuilPage extends StatefulWidget {
  final String userEmail;
  final String userName;
  final String userProfiles;

  const AcceuilPage({Key? key, required this.userEmail, required this.userName, required this.userProfiles}) : super(key: key);

  @override
  AcceuilPageState createState() => AcceuilPageState();
}

class AcceuilPageState extends State<AcceuilPage> {


  final List<String> bannerImages = [
    'assets/images/banner.jpg',
    'assets/images/tenue.jpg',
    'assets/images/black.jpg',
  ];

late Future<User> userDetails;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    appState.fetchPanierList(widget.userEmail);
    appState.fetchNotifications(widget.userEmail);
    appState.fetchsouhaitList(widget.userEmail);

    reloadPendingTransactions(widget.userEmail);
    appState.fetchPanierList(widget.userEmail);

    // userDetails = _fetchUserDetails(widget.userEmail);
  }
  
  //   Future<User> _fetchUserDetails(String email) async {
  //   try {
  //     UserRepository userRepository = UserRepository();
  //     List<User> users = await userRepository.getUser(email: email);
  //     return users.first; // Assuming the list contains one user
  //   } catch (e) {
  //     throw Exception('Failed to load user details: $e');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: PanierAppbar(userEmail: widget.userEmail),
      drawer: MonDrawer(
        userEmail: widget.userEmail,
      ),
      body:ListView(
            children: [
              SizedBox(
                height: 220,
                width: double.maxFinite,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Swiper(
                    autoplay: true,
                    autoplayDelay: 5000,
                    pagination: const SwiperPagination(
                      alignment: Alignment.bottomCenter,
                      builder: DotSwiperPaginationBuilder(
                        activeColor: Color(0xff198754),
                      ),
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          bannerImages[index],
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                    itemCount: bannerImages.length,
                  ),
                ),
              ),
              CreateurListWidget(userEmail: widget.userEmail),
              CategorieWidget(userEmail: widget.userEmail),
              ListArticleWidget(userEmail: widget.userEmail),
            ],
          ),
        );
  }
}


