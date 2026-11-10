import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/models/event.dart';
import '../../../../utils/utils.dart';

/// Muestra las opciones para compartir un evento mediante QR o la hoja
/// de compartir nativa del dispositivo.
Future<void> showEventShareOptions(
  BuildContext context,
  Event event,
) async {
  final eventData = jsonEncode({
    'id': event.id,
    'title': event.title,
    'description': event.description,
    'location': event.location,
    'date': formatDate(event.date),
    'url': event.url,
  });

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (bottomSheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Compartir evento',
                style: Theme.of(bottomSheetContext)
                    .textTheme
                    .titleLarge,
              ),
              const SizedBox(height: 16),
              Text(
                event.title,
                textAlign: TextAlign.center,
                style: Theme.of(bottomSheetContext)
                    .textTheme
                    .titleMedium,
              ),
              const SizedBox(height: 16),
              QrImageView(
                data: eventData,
                version: QrVersions.auto,
                size: 200,
              ),
              const SizedBox(height: 8),
              const Text(
                'Escanea el código QR para consultar los datos del evento.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share),
                  label: const Text('Compartir con otra aplicación'),
                  onPressed: () async {
                    Navigator.of(bottomSheetContext).pop();

                    await shareEvent(event);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Comparte los datos principales del evento mediante el sistema nativo.
Future<void> shareEvent(Event event) async {
  final buffer = StringBuffer()
    ..writeln(event.title)
    ..writeln()
    ..writeln('Fecha: ${formatDate(event.date)}')
    ..writeln('Ubicación: ${event.location}')
    ..writeln()
    ..writeln(event.description);

  if (event.url != null && event.url.toString().isNotEmpty) {
    buffer
      ..writeln()
      ..writeln('Más información: ${event.url}');
  }

  await Share.share(
    buffer.toString(),
    subject: event.title,
  );
}