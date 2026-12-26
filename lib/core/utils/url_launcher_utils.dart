import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/constants/constants.dart';

class UrlLauncherUtils {
  static String get _supportEmail =>
      dotenv.env['SUPPORT_EMAIL'] ?? 'support@manhcopc.com';

  static String get _privacyPolicyUrl =>
      dotenv.env['PRIVACY_POLICY_URL'] ?? '';

  static String get _termsOfServiceUrl =>
      dotenv.env['TERMS_OF_SERVICE_URL'] ?? '';

  /// Launch email with predefined subject
  static void launchEmail({
    String? email,
    String subject = 'Feedback for ${AppConstants.nameApp}',
  }) {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email ?? _supportEmail,
      query: _encodeQueryParameters(<String, String>{'subject': subject}),
    );
    launchUrl(emailLaunchUri);
  }

  /// Launch URL
  static void launchUrlString(String url) {
    if (url.isEmpty) return;
    launchUrl(Uri.parse(url));
  }

  /// Launch privacy policy URL
  static void launchPrivacyPolicy() {
    launchUrlString(_privacyPolicyUrl);
  }

  /// Launch terms of service URL
  static void launchTermsOfService() {
    launchUrlString(_termsOfServiceUrl);
  }

  /// Launch support email
  static void launchSupportEmail() {
    launchEmail(subject: 'Support Request for ${AppConstants.nameApp}');
  }

  /// Launch feedback email
  static void launchFeedbackEmail() {
    launchEmail(subject: 'Feedback for ${AppConstants.nameApp}');
  }

  /// Encode query parameters for URL
  static String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
