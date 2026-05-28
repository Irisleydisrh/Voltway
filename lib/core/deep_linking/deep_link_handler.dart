import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:voltway/presentation/views/welcome_view.dart';

class DeepLinkHandler {
  static final _appLinks = AppLinks();

  static Future<void> handleInitialLink(BuildContext context) async {
    if (kIsWeb) return; // Skip on web platform

    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null && context.mounted) {
        _handleLink(context, initialUri.toString());
      }
    } catch (e) {
      debugPrint('Error handling initial deep link: $e');
    }
  }

  static void initUniLinks(BuildContext context) {
    if (kIsWeb) return; // Skip on web platform

    _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null && context.mounted) {
        _handleLink(context, uri.toString());
      }
    }, onError: (err) {
      debugPrint('Error handling deep link: $err');
    });
  }

  static void _handleLink(BuildContext context, String link) {
    if (link.startsWith('phase://reset-success')) {
      // Mostrar mensaje de éxito y redirigir a WelcomeView
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contraseña restablecida con éxito'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const WelcomeView()),
        (route) => false,
      );
    }
  }
}
