import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:npi/ui/orientation/data/ground_floor_zones.dart';
import 'package:npi/ui/orientation/data/basement_zones.dart';
import 'package:npi/ui/orientation/data/first_floor_zones.dart';
import 'package:npi/ui/orientation/data/second_floor_zones.dart';
import 'package:npi/ui/orientation/data/third_floor_zones.dart';
import 'package:npi/ui/orientation/data/fourth_floor_zones.dart';
import 'package:npi/ui/orientation/data/fifth_floor_zones.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

void main() {
  test(
    'contain projects normalized coordinates including letterbox margins',
    () {
      final portrait = floorImageRect(const Size(400, 800));
      expect(portrait, const Rect.fromLTWH(0, 250, 400, 300));
      expect(
        projectMapPoint(portrait, const Offset(.5, .5)),
        const Offset(200, 400),
      );
      final landscape = floorImageRect(const Size(1000, 300));
      expect(landscape, const Rect.fromLTWH(300, 0, 400, 300));
      expect(
        projectMapPoint(landscape, const Offset(1, 1)),
        const Offset(700, 300),
      );
      for (final zone in [
        ...groundFloorZones,
        ...basementZones,
        ...firstFloorZones,
        ...secondFloorZones,
        ...thirdFloorZones,
        ...fourthFloorZones,
        ...fifthFloorZones,
      ]) {
        for (final polygon in [...zone.polygons, ...zone.holes]) {
          expect(polygon.length, greaterThanOrEqualTo(3));
          for (final p in [...polygon, zone.marker]) {
            expect(p.dx, inInclusiveRange(0, 1));
            expect(p.dy, inInclusiveRange(0, 1));
          }
        }
      }
    },
  );

  test(
    'library fill excludes the central atrium at different viewport sizes',
    () {
      for (final size in [const Size(400, 800), const Size(1000, 300)]) {
        final rect = floorImageRect(size);
        final library = firstFloorZones.first;
        final path = zonePath(library, rect);
        expect(
          path.contains(
            projectMapPoint(rect, const Offset(399 / 1024, 350 / 768)),
          ),
          isFalse,
        );
        expect(path.contains(projectMapPoint(rect, library.marker)), isTrue);
      }
    },
  );

  testWidgets(
    'basement and ground zones switch with their floor and preserve the transform',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: InsideView()));
      await tester.pumpAndSettle();
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      final controller = viewer.transformationController!;
      expect(find.byKey(const ValueKey('zone-marker-hall')), findsOneWidget);
      final transform = Matrix4.identity()
        ..setEntry(0, 0, 4)
        ..setEntry(1, 1, 4)
        ..setEntry(0, 3, -100);
      controller.value = transform;
      await tester.pump();
      expect(
        find.ancestor(
          of: find.byKey(const ValueKey('zone-marker-hall')),
          matching: find.byType(InteractiveViewer),
        ),
        findsOneWidget,
      );
      tester.widget<Slider>(find.byType(Slider)).onChanged!(0);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zone-marker-hall')), findsNothing);
      expect(
        find.byKey(const ValueKey('zone-marker-cafeteria')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('zone-marker-comedor')), findsOneWidget);
      expect(find.text('1. Cafetería'), findsOneWidget);
      expect(find.text('2. Comedor'), findsOneWidget);
      expect(controller.value, transform);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(2);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zone-marker-hall')), findsNothing);
      expect(
        find.byKey(const ValueKey('zone-marker-biblioteca')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('zone-marker-aulas-1')), findsOneWidget);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(3);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('zone-marker-biblioteca')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('zone-marker-despachos-2')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('zone-marker-aulas-2')), findsOneWidget);
      expect(controller.value, transform);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(4);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zone-marker-aulas-2')), findsNothing);
      expect(
        find.byKey(const ValueKey('zone-marker-despachos-3')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('zone-marker-aulas-3')), findsOneWidget);
      expect(controller.value, transform);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(5);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zone-marker-aulas-3')), findsNothing);
      expect(
        find.byKey(const ValueKey('zone-marker-despachos-4')),
        findsOneWidget,
      );
      expect(controller.value, transform);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(6);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('zone-marker-despachos-4')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('zone-marker-sala-usos-multiples')),
        findsOneWidget,
      );
      expect(find.text('1. Sala de usos múltiples'), findsOneWidget);
      expect(controller.value, transform);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(1);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('zone-marker-hall')), findsOneWidget);
      expect(controller.value, transform);
      await tester.tap(find.text('Restablecer vista'));
      await tester.pump();
      expect(controller.value, Matrix4.identity());
    },
  );

  testWidgets('render trial for visual review', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      final font = FontLoader('ReviewFont')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf')
                  .readAsBytes(),
            ),
          ),
        );
      await font.load();
    });
    const fifthPreview = bool.fromEnvironment('FIFTH_PREVIEW');
    const fourthPreview = bool.fromEnvironment('FOURTH_PREVIEW');
    const thirdPreview = bool.fromEnvironment('THIRD_PREVIEW');
    const secondPreview = bool.fromEnvironment('SECOND_PREVIEW');
    const firstPreview = bool.fromEnvironment('FIRST_PREVIEW');
    const basementPreview = bool.fromEnvironment('BASEMENT_PREVIEW');
    const asset = fifthPreview
        ? 'assets/orientation/QuintaSola.jpg'
        : fourthPreview
        ? 'assets/orientation/CuartaSola.jpg'
        : thirdPreview
        ? 'assets/orientation/TerceraSola.jpg'
        : secondPreview
        ? 'assets/orientation/SegundaSola.jpg'
        : firstPreview
        ? 'assets/orientation/PrimeraSola.jpg'
        : basementPreview
        ? 'assets/orientation/SotanoSola.jpg'
        : 'assets/orientation/BajaSola.jpg';
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'ReviewFont'),
        home: RepaintBoundary(
          key: key,
          child: const Material(
            child: FloorMap(
              asset: asset,
              label: 'Baja',
              zones: fifthPreview
                  ? fifthFloorZones
                  : fourthPreview
                  ? fourthFloorZones
                  : thirdPreview
                  ? thirdFloorZones
                  : secondPreview
                  ? secondFloorZones
                  : firstPreview
                  ? firstFloorZones
                  : basementPreview
                  ? basementZones
                  : groundFloorZones,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => precacheImage(const AssetImage(asset), key.currentContext!),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        fifthPreview
            ? '/tmp/orientation-fifth-preview.png'
            : fourthPreview
            ? '/tmp/orientation-fourth-preview.png'
            : thirdPreview
            ? '/tmp/orientation-third-preview.png'
            : secondPreview
            ? '/tmp/orientation-second-preview.png'
            : firstPreview
            ? '/tmp/orientation-first-preview.png'
            : basementPreview
            ? '/tmp/orientation-basement-preview.png'
            : '/tmp/orientation-zones-preview.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }, skip: !const bool.fromEnvironment('ZONE_PREVIEW'));
}
