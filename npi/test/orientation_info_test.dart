import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets(
      'right modal blocks the background and preserves state at $size',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(const MaterialApp(home: InsideView()));
        await tester.pumpAndSettle();
        tester.widget<Slider>(find.byType(Slider)).onChanged!(2);
        await tester.pumpAndSettle();
        final viewerFinder = find.byType(InteractiveViewer);
        final before = tester.getRect(viewerFinder);
        final controller = tester
            .widget<InteractiveViewer>(viewerFinder)
            .transformationController!;
        final matrix = Matrix4.identity()
          ..setEntry(0, 0, 1.1)
          ..setEntry(1, 1, 1.1);
        controller.value = matrix;
        await tester.pump();
        final sliderPoint = tester.getCenter(find.byType(Slider));
        final panel = find.byKey(const ValueKey('zone-info-panel'));
        for (final closeMethod in ['button', 'barrier', 'back']) {
          await tester.tap(
            find.byKey(const ValueKey('zone-marker-biblioteca')),
          );
          await tester.pumpAndSettle();
          expect(panel, findsOneWidget);
          final rect = tester.getRect(panel);
          expect(rect.right, size.width);
          expect(rect.top, 0);
          expect(rect.height, size.height);
          expect(rect.width, (size.width * .85).clamp(0.0, 360.0));
          expect(tester.getRect(viewerFinder), before);
          expect(
            tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
            'biblioteca',
          );
          // Gestures behind the panel must never reach the map or slider.
          await tester.dragFrom(sliderPoint, const Offset(20, 0));
          await tester.pumpAndSettle();
          expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
          expect(controller.value, matrix);
          if (panel.evaluate().isEmpty) {
            // A gesture on the barrier may dismiss; reopen to exercise each close path.
            await tester.tap(
              find.byKey(const ValueKey('zone-marker-biblioteca')),
            );
            await tester.pumpAndSettle();
          }
          switch (closeMethod) {
            case 'button':
              await tester.tap(find.widgetWithIcon(IconButton, Icons.close));
            case 'barrier':
              await tester.tapAt(Offset(8, size.height / 2));
            case 'back':
              await tester.binding.handlePopRoute();
          }
          await tester.pumpAndSettle();
          expect(panel, findsNothing);
          expect(find.byType(InsideView), findsOneWidget);
          expect(controller.value, matrix);
          expect(
            tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
            isNull,
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('every marker opens its own description and floor at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: InsideView()));
      await tester.pumpAndSettle();
      var opened = 0;
      for (var index = 0; index < orientationFloors.length; index++) {
        tester.widget<Slider>(find.byType(Slider)).onChanged!(index.toDouble());
        await tester.pumpAndSettle();
        final zones = tester.widget<FloorMap>(find.byType(FloorMap)).zones;
        for (final zone in zones) {
          await tester.tap(find.byKey(ValueKey('zone-marker-${zone.id}')));
          await tester.pumpAndSettle();
          final panel = find.byKey(const ValueKey('zone-info-panel'));
          expect(panel, findsOneWidget);
          for (final text in [
            zone.name,
            'Planta: ${orientationFloors[index].name}',
            'Información provisional',
            zone.description,
          ]) {
            expect(
              find.descendant(of: panel, matching: find.text(text)),
              findsOneWidget,
            );
          }
          expect(zone.description.trim(), isNotEmpty);
          expect(
            tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
            zone.id,
          );
          if (zone.id == 'comedor') {
            expect(
              zone.description,
              contains('Tarjeta Universitaria Inteligente (TUI)'),
            );
          }
          await tester.tap(find.widgetWithIcon(IconButton, Icons.close));
          await tester.pumpAndSettle();
          expect(panel, findsNothing);
          expect(
            tester.widget<Slider>(find.byType(Slider)).value,
            index.toDouble(),
          );
          expect(
            tester.widget<FloorMap>(find.byType(FloorMap)).selectedZoneId,
            isNull,
          );
          expect(tester.takeException(), isNull);
          opened++;
        }
      }
      expect(opened, 14);
    });
  }

  testWidgets('open panel adapts to rotation and respects safe areas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(const MaterialApp(home: InsideView()));
    await tester.pumpAndSettle();
    tester.widget<Slider>(find.byType(Slider)).onChanged!(2);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('zone-marker-biblioteca')));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(844, 390);
    tester.view.padding = const FakeViewPadding(
      left: 24,
      right: 24,
      bottom: 16,
    );
    await tester.pumpAndSettle();
    final panel = find.byKey(const ValueKey('zone-info-panel'));
    expect(tester.getRect(panel), const Rect.fromLTWH(460, 0, 360, 374));
    expect(
      find.widgetWithIcon(IconButton, Icons.close).hitTestable(),
      findsOneWidget,
    );
    final scroll = find.descendant(
      of: panel,
      matching: find.byType(SingleChildScrollView),
    );
    await tester.drag(scroll, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('capture modal in portrait and landscape', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      final loader = FontLoader('PanelPreview')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf')
                  .readAsBytes(),
            ),
          ),
        );
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      tester.view.physicalSize = size;
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'PanelPreview'),
            home: const InsideView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester.widget<Slider>(find.byType(Slider)).onChanged!(2);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/orientation/PrimeraSola.jpg'),
          tester.element(find.byType(InsideView)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('zone-marker-biblioteca')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final orientation = size.width > size.height ? 'landscape' : 'portrait';
        await File('/tmp/orientation-panel-$orientation.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.tap(find.widgetWithIcon(IconButton, Icons.close));
      await tester.pumpAndSettle();
      if (size.width > size.height) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('/tmp/orientation-compact-landscape.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    }
  }, skip: !const bool.fromEnvironment('PANEL_PREVIEW'));
}
