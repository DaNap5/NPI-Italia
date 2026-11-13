import 'dart:async';

import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/data/ground_floor_zones.dart';
import 'package:npi/ui/orientation/data/basement_zones.dart';
import 'package:npi/ui/orientation/data/first_floor_zones.dart';
import 'package:npi/ui/orientation/data/second_floor_zones.dart';
import 'package:npi/ui/orientation/data/third_floor_zones.dart';
import 'package:npi/ui/orientation/data/fourth_floor_zones.dart';
import 'package:npi/ui/orientation/data/fifth_floor_zones.dart';
import 'package:npi/ui/orientation/models/map_zone.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/mock_gps_permission_dialog.dart';
import 'package:npi/ui/orientation/widgets/zone_info_panel.dart';

/// Ordered levels share the same framing, so the viewport can remain fixed.
const orientationFloors = <({String name, String asset})>[
  (name: 'Sótano', asset: 'SotanoSola.jpg'),
  (name: 'Baja', asset: 'BajaSola.jpg'),
  (name: 'Primera', asset: 'PrimeraSola.jpg'),
  (name: 'Segunda', asset: 'SegundaSola.jpg'),
  (name: 'Tercera', asset: 'TerceraSola.jpg'),
  (name: 'Cuarta', asset: 'CuartaSola.jpg'),
  (name: 'Quinta', asset: 'QuintaSola.jpg'),
];

class InsideView extends StatefulWidget {
  const InsideView({
    super.key,
    this.title = 'Vista superior de la ETSIIT',
    this.initialFloorIndex = 1,
    this.additionalZonesByFloor = const {},
    this.onZoneSelected,
  });

  final String title;
  final int initialFloorIndex;
  final Map<int, List<MapZone>> additionalZonesByFloor;
  final Future<void> Function(MapZone zone)? onZoneSelected;

  @override
  State<InsideView> createState() => _InsideViewState();
}

class _InsideViewState extends State<InsideView> {
  final _transformation = TransformationController();
  final _mapKey = GlobalKey();
  late int _floorIndex = widget.initialFloorIndex;
  bool _preloaded = false;
  MapZone? _selectedZone;
  Timer? _selectionTimer;
  int _selectionGeneration = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_preloaded) {
      _preloaded = true;
      for (final floor in orientationFloors) {
        precacheImage(AssetImage('assets/orientation/${floor.asset}'), context);
      }
    }
  }

  @override
  void dispose() {
    _selectionTimer?.cancel();
    _transformation.dispose();
    super.dispose();
  }

  Future<void> _selectZone(MapZone zone) async {
    _selectionTimer?.cancel();
    final generation = ++_selectionGeneration;
    setState(() => _selectedZone = zone);
    _selectionTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted && generation == _selectionGeneration) {
        setState(() => _selectedZone = null);
      }
    });
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || generation != _selectionGeneration) return;
    await widget.onZoneSelected?.call(zone);
  }

  Future<void> _openZone(MapZone zone) async {
    if (_selectedZone != null) return;
    final floorName = orientationFloors[_floorIndex].name;
    setState(() => _selectedZone = zone);
    bool? gpsGranted;
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Cerrar información',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (dialogContext, animation, secondaryAnimation) => SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: (constraints.maxWidth * .85).clamp(0.0, 360.0),
                height: constraints.maxHeight,
                child: ZoneInfoPanel(
                  zone: zone,
                  floorName: floorName,
                  onClose: () => Navigator.of(dialogContext).pop(),
                  onDirections: () async {
                    if (zone.id != 'faculty-entrance') return;
                    final decision = await showMockGpsPermissionDialog(
                      dialogContext,
                    );
                    if (!dialogContext.mounted || decision == null) return;
                    gpsGranted = decision;
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ),
            ),
          ),
        ),
        transitionBuilder: (context, animation, secondaryAnimation, child) =>
            SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
      );
    } finally {
      if (mounted) setState(() => _selectedZone = null);
    }
    if (mounted && gpsGranted != null) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DirectionsPage(
            initialDestination: DirectionsDestination.facultyEntrance,
            initialGpsGranted: gpsGranted,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final floor = orientationFloors[_floorIndex];
    final floorZones = switch (_floorIndex) {
      0 => basementZones,
      1 => groundFloorZones,
      2 => firstFloorZones,
      3 => secondFloorZones,
      4 => thirdFloorZones,
      5 => fourthFloorZones,
      6 => fifthFloorZones,
      _ => const <MapZone>[],
    };
    final additionalZones = widget.additionalZonesByFloor[_floorIndex];
    final zones = additionalZones == null
        ? floorZones
        : [...floorZones, ...additionalZones];
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width > screen.height && screen.shortestSide < 600;
    final map = ClipRect(
      key: _mapKey,
      child: InteractiveViewer(
        transformationController: _transformation,
        minScale: 1,
        maxScale: 4,
        child: SizedBox.expand(
          child: FloorMap(
            asset: 'assets/orientation/${floor.asset}',
            label: 'ETSIIT: planta ${floor.name}',
            zones: zones,
            selectedZoneId: _selectedZone?.id,
            onZoneTap: widget.onZoneSelected == null ? _openZone : _selectZone,
            onPolygonTap: widget.onZoneSelected == null
                ? _openZone
                : _selectZone,
          ),
        ),
      ),
    );
    final legend = SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final zone in zones)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 12, color: zone.color),
                  const SizedBox(width: 6),
                  Text('${zone.number}. ${zone.name}'),
                ],
              ),
            ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: compact
            ? Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: map),
                        legend,
                      ],
                    ),
                  ),
                  SizedBox(
                    key: const ValueKey('compact-floor-controls'),
                    width: 64,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: _floorSlider(floor.name),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      for (var i = 6; i >= 0; i--)
                                        Semantics(
                                          selected: i == _floorIndex,
                                          label: orientationFloors[i].name,
                                          child: Text(
                                            const [
                                              'S',
                                              'B',
                                              '1',
                                              '2',
                                              '3',
                                              '4',
                                              '5',
                                            ][i],
                                            key: ValueKey('floor-label-$i'),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: i == _floorIndex
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: i == _floorIndex
                                                  ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                  : null,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Semantics(
                          label: 'Restablecer vista',
                          child: IconButton(
                            key: const ValueKey('reset-map-view'),
                            onPressed: _resetView,
                            icon: const Icon(Icons.center_focus_strong),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(child: map),
                  legend,
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Planta: ${floor.name}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        _floorSlider(floor.name),
                        TextButton.icon(
                          onPressed: _resetView,
                          icon: const Icon(Icons.center_focus_strong),
                          label: const Text('Restablecer vista'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _resetView() => _transformation.value = Matrix4.identity();

  Widget _floorSlider(String name) => Slider(
    value: _floorIndex.toDouble(),
    min: 0,
    max: 6,
    divisions: 6,
    label: name,
    semanticFormatterCallback: (value) => orientationFloors[value.round()].name,
    onChanged: (value) => setState(() {
      _selectionTimer?.cancel();
      _selectionGeneration++;
      _floorIndex = value.round();
      _selectedZone = null;
    }),
  );
}
