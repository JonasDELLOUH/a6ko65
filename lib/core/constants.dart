
import 'dart:ui';

class Constants {
  static const String paymentApi = 'https://api.feexpay.me/api/transactions/public';
  static const String apiKey = 'fp_INhZqmvuUCXnSCl8OlwGXqbPSdhM117V0GG1PdLnNsPt2kIstHHSiaQdoDPg7d9g';
  static const String shopKey = '6640fd99a54a1717e18b4942';
  // static const String baseUrl = 'https://master.d5es9q1y0mior.amplifyapp.com'; Production
  static const String baseUrl = 'https://a6ko.bj';
  // static const String baseUrl = 'http://192.168.100.3:3000';
  static const String articleDefaultImage = 'https://img.icons8.com/?size=1000&id=xrSn9N56jUGh&format=png&color=00ff00';
  static const String githubClientId = 'Ov23li2T7r03u4obsFFT';
  static const String callbackUrlScheme = 'a6ko';
  static const String googleClientId = '430097274843-6j9i62mv47rv0shqak9e3tv9ovb8rivk.apps.googleusercontent.com';
  static const String googleClientSecret = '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';
  static const  paymentUrls= {
    'MTN_BENIN': '/requesttopay/mtn',
    'MOOV_BENIN': '/requesttopay/moov',
    'TOGOCOM': '/requesttopay/togocom_tg',
    'MOOV_TOGO': '/requesttopay/moov_tg',
    'MOOV_BF': '/requesttopay/moov_bf',
    'ORANGE_BF': '/requesttopay/orange_bf',
    'ORANGE_SN': '/requesttopay/orange_sn',
    'FREE_SN': '/requesttopay/free_sn',
    'MTN_CI': '/requesttopay/mtn_ci',
    'MOOV_CI': '/requesttopay/moov_ci',
    'WAVE_CI': '/requesttopay/wave_ci',
    'ORANGE_CI': '/requesttopay/orange_ci',
    'MTN_CM': '/requesttopay/mtn_cm',
    'ORANGE_CM': '/requesttopay/orange_cm',
    'MTN_CG': '/requesttopay/mtn_cg',
    'CARD': '/initcard',
  };

  static const Color successColor = Color(0xFF4CAF50); // Green color for success
  static const Color errorColor = Color(0xFFF44336);   // Red color for error
  static const Color lineColor = Color(0xFFE0E0E0);    // Default line color (grey)
  static const double defaultPadding = 16.0;            // Default padding used throughout the app
  static const double defaultBorderRadious = 8.0;
}