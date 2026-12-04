// Miscellanea apre collegamenti pubblici dei servizi e delle sezioni informative.
// Questo helper gestisce gli esiti e gli errori del lancio dei link esterni.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openExternalUrl(BuildContext context, Uri uri) async {
  try {
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      _showLinkError(context, 'No se pudo abrir el enlace.');
    }
  } on PlatformException catch (error) {
    if (context.mounted) {
      _showLinkError(
        context,
        'Error al abrir el enlace: ${error.message ?? error.code}',
      );
    }
  } on MissingPluginException {
    if (context.mounted) {
      _showLinkError(context, 'El sistema no puede abrir este enlace.');
    }
  }
}

void _showLinkError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
