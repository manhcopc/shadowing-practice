import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();
  static const nameApp = 'Shadowing Practice';
  static const String defaultShadowApiUrl =
      'https://shadowing-practice-api.manhcopc.workers.dev';
  static final String baseUrlFunction = dotenv.env['API_URL_FUNCTION'] ?? '';

  static const String androidPackageName = 'com.manhcopc.echo';
  static const String iosPackageName = 'com.manhcopc.echo';
  // TODO: Set Apple App Store numeric ID after creating the app in App Store Connect.
  static const String appStoreId = '';
  static const titleHome = 'Home';
  static const titleProfile = 'Profile';
}
