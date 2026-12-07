// Questi test verificano la navigazione mockup e la gestione degli input Leap Motion.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/miscellaneous/input/leap_event.dart';
import 'package:npi/miscellaneous/input/leap_websocket_service.dart';
import 'package:npi/miscellaneous/miscellaneous_page.dart';

void main() {
  Future<void> pumpTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  Future<void> pumpContent(WidgetTester tester) async {
    for (var index = 0; index < 10; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<FakeLeapWebSocketService> pumpMiscellaneousPage(
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final leapService = FakeLeapWebSocketService();
    await tester.pumpWidget(
      MaterialApp(
        home: MiscellaneousPage(key: UniqueKey(), leapService: leapService),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      leapService.dispose();
    });
    return leapService;
  }

  testWidgets(
    'Asistencia opens its section and the mock gesture returns to services',
    (tester) async {
      await pumpMiscellaneousPage(tester);

      expect(find.text('Vista del sensor'), findsNothing);
      expect(find.text('Detectado'), findsNothing);
      final homeHeaderTop = tester
          .getTopLeft(find.text('¿Qué necesitas hoy?'))
          .dy;

      await tester.tap(find.text('Asistencia'));
      await pumpTransition(tester);

      expect(
        tester.getTopLeft(find.text('Asistencia')).dy,
        closeTo(homeHeaderTop, 1),
      );
      expect(find.text('Secretaría'), findsNWidgets(2));

      await tester.tap(find.text('Becas y SAE').first);
      await tester.pump();
      expect(find.text('Becas y SAE'), findsNWidgets(2));

      await tester.tap(find.text('Simular regreso al inicio'));
      await pumpTransition(tester);

      expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);
      expect(find.text('Vista del sensor'), findsNothing);
      expect(find.text('Detectado'), findsNothing);
    },
  );

  testWidgets('Leap Motion selects a service and its section categories', (
    tester,
  ) async {
    final leapService = await pumpMiscellaneousPage(tester);

    leapService.emit(
      const LeapHandTracking(
        isHandDetected: true,
        normalizedX: 0.75,
        normalizedY: 0.75,
      ),
    );
    await tester.pump();
    leapService.emit(const LeapGestureDetected(LeapGestureType.pinch));
    await pumpTransition(tester);

    expect(find.text('Deporte'), findsOneWidget);
    expect(find.text('Instalaciones'), findsNWidgets(2));

    leapService.emit(
      const LeapHandTracking(isHandDetected: true, normalizedX: 0.99),
    );
    await tester.pump();
    leapService.emit(const LeapGestureDetected(LeapGestureType.pinch));
    await tester.pump();
    expect(find.text('QR Deporte'), findsNWidgets(2));

    leapService.emit(const LeapGestureDetected(LeapGestureType.swipeUp));
    await pumpTransition(tester);
    expect(find.text('Transporte'), findsOneWidget);

    leapService.emit(const LeapGestureDetected(LeapGestureType.closedFist));
    await pumpTransition(tester);
    expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);
  });

  testWidgets(
    'Comedor selects its first category and returns home by gesture',
    (tester) async {
      final leapService = await pumpMiscellaneousPage(tester);

      await tester.tap(find.text('Cafeteria'));
      await pumpTransition(tester);
      expect(find.text('Tostadas'), findsNWidgets(2));
      expect(find.text('Vista del sensor'), findsNothing);

      leapService.emit(const LeapGestureDetected(LeapGestureType.openHand));
      await tester.pump();
      expect(find.text('Comedor Universitario'), findsOneWidget);

      leapService.emit(const LeapGestureDetected(LeapGestureType.tiltUp));
      await tester.pump();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.text('Pizza').first);
      await tester.pump();
      expect(find.text('Pizza'), findsNWidgets(2));
      expect(find.textContaining('Porción Pizza Margarita'), findsOneWidget);

      await tester.tap(find.text('Simular gesto para volver'));
      await pumpTransition(tester);
      expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);

      await tester.tap(find.text('Cafeteria'));
      await pumpTransition(tester);
      expect(find.text('Tostadas'), findsNWidgets(2));
    },
  );

  testWidgets('Comedor keeps open-hand neutral and tilts through fixed pages', (
    tester,
  ) async {
    final leapService = await pumpMiscellaneousPage(tester);

    leapService.emit(const LeapGestureDetected(LeapGestureType.swipeDown));
    await pumpTransition(tester);
    expect(find.text('Comedor Universitario'), findsOneWidget);

    leapService.emit(const LeapGestureDetected(LeapGestureType.closedFist));
    await pumpTransition(tester);
    expect(find.text('¿Qué necesitas hoy?'), findsOneWidget);
  });
}

class FakeLeapWebSocketService extends LeapWebSocketService {
  final StreamController<LeapEvent> _controller =
      StreamController<LeapEvent>.broadcast(sync: true);

  @override
  Stream<LeapEvent> get events => _controller.stream;

  @override
  void connect() {}

  @override
  void dispose() {
    _controller.close();
  }

  void emit(LeapEvent event) => _controller.add(event);
}
