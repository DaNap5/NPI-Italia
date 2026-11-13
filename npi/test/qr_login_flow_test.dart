import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/data/repositories/user/user_repository.dart';
import 'package:npi/domain/models/qr_scan_result.dart';
import 'package:npi/ui/auth/qr/widgets/qr_scan_page.dart';
import 'package:npi/ui/home/widgets/schedule_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('cancelled camera scan stays on QR login without an error', (
    tester,
  ) async {
    final result = Completer<QrScanResult?>();
    var scanCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: QrScanPage(
          scanQr: (_) {
            scanCount++;
            return result.future;
          },
        ),
      ),
    );

    await tester.tap(find.text('Escanear QR'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(scanCount, 1);
    result.complete(null);
    await tester.pumpAndSettle();

    expect(find.byType(QrScanPage), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    expect(await UserRepository().getUserSession(), isNull);
  });

  testWidgets('valid QR stores the session and opens unified Home once', (
    tester,
  ) async {
    var scanCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: QrScanPage(
          scanQr: (_) async {
            scanCount++;
            return QrScanResult(rawValue: '  student@example.com  ');
          },
        ),
      ),
    );

    await tester.tap(find.text('Escanear QR'));
    await tester.pumpAndSettle();
    expect(scanCount, 1);
    expect(await UserRepository().getUserSession(), 'student@example.com');
    expect(find.byType(QrScanPage), findsNothing);
    expect(find.byType(ScheduleScreen), findsOneWidget);
  });
}
