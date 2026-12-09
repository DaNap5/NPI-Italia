import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:npi/storage/local_store.dart';

/// Gestisce i QR con schema `npi-tui://validate`.
/// Ritorna `true` se il QR era una richiesta di validazione TUI.
Future<bool> handleTuiQrIfNeeded(BuildContext context, String rawQr) async {
  final uri = Uri.tryParse(rawQr);
  if (uri == null || uri.scheme != 'npi-tui' || uri.host != 'validate') {
    return false;
  }

  final ref = uri.queryParameters['ref']?.trim() ?? '';
  final callback = uri.queryParameters['callback']?.trim() ?? '';

  final prefs = await SharedPreferences.getInstance();
  final username = LocalStore(prefs).readUsername();

  if (!context.mounted) return true;

  // 1. Utente ospite / non registrato -> blocco
  if (username == null) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0A1222),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFFFCA28), width: 1.5),
        ),
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: Color(0xFFFFCA28)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Acceso restringido',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: const Text(
          'Esta validación TUI solo está disponible para usuarios registrados con sesión iniciada en la aplicación.',
          style: TextStyle(color: Color(0xFFE2E8F0), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Entendido',
              style: TextStyle(
                color: Color(0xFFFFCA28),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    return true;
  }

  // 2. Utente registrato -> conferma e invio al chiosco
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF0A1222),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFF00E676), width: 1.5),
      ),
      title: const Row(
        children: [
          Icon(Icons.credit_card_rounded, color: Color(0xFF00E676)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Validar TUI',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: Text(
        'Vas a validar el acceso a la Sala de Estudiantes ETSIIT con tu cuenta:\n\n$username\nRef: $ref',
        style: const TextStyle(color: Color(0xFFE2E8F0), height: 1.4),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E676),
            foregroundColor: const Color(0xFF08101E),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Confirmar TUI',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return true;

  final ok = await _sendTuiValidation(
    callbackUrl: callback,
    ref: ref,
    username: username,
  );

  if (!context.mounted) return true;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? 'TUI validada correctamente ($ref)'
            : 'No se pudo conectar con el tótem. Comprueba que estás en la misma red Wi-Fi.',
      ),
      backgroundColor: ok ? const Color(0xFF065F46) : const Color(0xFF991B1B),
    ),
  );

  return true;
}

Future<bool> _sendTuiValidation({
  required String callbackUrl,
  required String ref,
  required String username,
}) async {
  final uri = Uri.tryParse(callbackUrl);
  if (uri == null) return false;

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode({'ref': ref, 'username': username}));
    final response = await request.close();
    return response.statusCode == HttpStatus.ok;
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}