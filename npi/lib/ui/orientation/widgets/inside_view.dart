import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:npi/data/repositories/gyroscope/gyroscope_repository_impl.dart';
import 'package:npi/data/repositories/linear_accelerometer/linear_accelerometer_repository_impl.dart';
import 'package:npi/domain/models/floor_motion.dart';
import 'package:npi/domain/use_cases/inside_view_motion_use_case/calibrate_floor_motion_use_case.dart';
import 'package:npi/domain/use_cases/inside_view_motion_use_case/process_floor_motion_use_case.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/data/ground_floor_zones.dart';
import 'package:npi/ui/orientation/data/basement_zones.dart';
import 'package:npi/ui/orientation/data/fifth_floor_zones.dart';
import 'package:npi/ui/orientation/data/first_floor_zones.dart';
import 'package:npi/ui/orientation/data/fourth_floor_zones.dart';
import 'package:npi/ui/orientation/data/ground_floor_zones.dart';
import 'package:npi/ui/orientation/data/second_floor_zones.dart';
import 'package:npi/ui/orientation/data/third_floor_zones.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/models/map_zone.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';
import 'package:npi/ui/orientation/view_models/inside_view_model.dart';
import 'package:npi/ui/orientation/widgets/floor_map.dart';
import 'package:npi/ui/orientation/widgets/inside_orientation_tutorial.dart';
import 'package:npi/ui/orientation/widgets/mock_gps_permission_dialog.dart';
import 'package:npi/ui/orientation/widgets/zone_info_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    this.locationRepository,
  });

  final String title;
  final int initialFloorIndex;
  final Map<int, List<MapZone>> additionalZonesByFloor;
  final Future<void> Function(MapZone zone)? onZoneSelected;
  final LocationRepository? locationRepository;

  @override
  State<InsideView> createState() => _InsideViewState();
}

class _InsideViewState extends State<InsideView> {
  final _transformation = TransformationController();
  final _mapKey = GlobalKey();
  bool _preloaded = false;
  MapZone? _selectedZone;
  Timer? _selectionTimer;
  int _selectionGeneration = 0;
  bool _tutorialCheckStarted = false;

  late final InsideViewModel _viewModel;
  int get _floorIndex => _viewModel.floorIndex;

  int _lastFloorIndex = 1;
  FloorMotionError _lastError = FloorMotionError.none;
  int _lastFeedbackId = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_preloaded) {
      _preloaded = true;

      for (final floor in orientationFloors) {
        precacheImage(
          AssetImage('assets/orientation/${floor.asset}'),
          context,
        );
      }
    }

    if (!_tutorialCheckStarted) {
      _tutorialCheckStarted = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTutorialIfNeeded();
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _lastFloorIndex = widget.initialFloorIndex.clamp(0, 6);

    _viewModel = InsideViewModel(
      repository: LinearAccelerometerRepositoryImpl(),
      gyroscopeRepository: GyroscopeRepositoryImpl(),
      processFloorMotion: ProcessFloorMotionUseCase(),
      calibrateFloorMotion: CalibrateFloorMotionUseCase(),
      initialFloorIndex: widget.initialFloorIndex,
    );

    _viewModel.addListener(_onViewModelChanged);
  }

  Future<void> _openTutorial() async {
    final completed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => InsideOrientationTutorial(
        viewModel: _viewModel,
      ),
    );

    if (!mounted) return;

    if (completed == true) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('inside_orientation_tutorial_completed', true);
    }
  }

  Future<void> _showTutorialIfNeeded() async {
    final preferences = await SharedPreferences.getInstance();
    const tutorialKey = 'inside_orientation_tutorial_completed';
    final tutorialCompleted = preferences.getBool(tutorialKey) ?? false;

    if (!mounted || tutorialCompleted) return;

    await _openTutorial();
  }

  void _onViewModelChanged() {
    if (!mounted) return;

    if (_lastFloorIndex != _viewModel.floorIndex) {
      _lastFloorIndex = _viewModel.floorIndex;
      HapticFeedback.mediumImpact();
      _selectedZone = null;
    }

    if (_viewModel.motionError != FloorMotionError.none &&
        _lastError != _viewModel.motionError) {
      HapticFeedback.heavyImpact();
    }

    _lastError = _viewModel.motionError;

    if (_lastFeedbackId != _viewModel.feedbackId) {
      _lastFeedbackId = _viewModel.feedbackId;
      _playFeedbackSound(_viewModel.feedbackType);
    }

    setState(() {});
  }

  void _playFeedbackSound(MotionFeedbackType? type) {
    switch (type) {
      case MotionFeedbackType.success:
        SystemSound.play(SystemSoundType.click);
        break;

      case MotionFeedbackType.warning:
      case MotionFeedbackType.error:
        SystemSound.play(SystemSoundType.alert);
        break;

      case null:
        break;
    }
  }

  Widget _buildFeedbackBanner(BuildContext context) {
    final message = _viewModel.feedbackMessage;
    final type = _viewModel.feedbackType;

    if (message == null || type == null) {
      return const SizedBox.shrink();
    }

    final Color backgroundColor;
    final Color foregroundColor;
    final IconData icon;

    switch (type) {
      case MotionFeedbackType.success:
        backgroundColor = Colors.green.shade100;
        foregroundColor = Colors.green.shade900;
        icon = Icons.check_circle_outline;

      case MotionFeedbackType.warning:
        backgroundColor = Colors.orange.shade100;
        foregroundColor = Colors.orange.shade900;
        icon = Icons.warning_amber_rounded;

      case MotionFeedbackType.error:
        backgroundColor = Colors.red.shade100;
        foregroundColor = Colors.red.shade900;
        icon = Icons.error_outline;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Container(
          key: ValueKey(_viewModel.feedbackId),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: foregroundColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: foregroundColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();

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
    var openDirections = false;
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
                  onDirections: () {
                    if (zone.id != 'faculty-entrance') return;
                    openDirections = true;
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ),
            ),
          ),
        ),
        transitionBuilder: (context, animation, secondaryAnimation, child) =>
            SlideTransition(
          position: Tween<Offset>(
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
    if (mounted && openDirections) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DirectionsPage(
            initialDestination: DirectionsDestination.facultyEntrance,
            locationRepository: widget.locationRepository,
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
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            key: const ValueKey('recalibrate-tutorial-button'),
            tooltip: 'Tutorial y calibración',
            icon: const Icon(Icons.tune),
            onPressed: _openTutorial,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_viewModel.feedbackMessage != null)
              _buildFeedbackBanner(context),
            Expanded(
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
                                        child: Column(
                                          children: [
                                            Text(
                                              'Planta: ${floor.name}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                              'Inclina hacia adelante para bajar',
                                              textAlign: TextAlign.center,
                                            ),
                                            const Text(
                                              'Inclina hacia atrás para subir',
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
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
                                                label:
                                                    orientationFloors[i].name,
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
                                                  key: ValueKey(
                                                    'floor-label-$i',
                                                  ),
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
                              Column(
                                children: [
                                  Text(
                                    'Planta: ${floor.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  _floorSlider(floor.name),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Inclina el teléfono hacia adelante para bajar',
                                    textAlign: TextAlign.center,
                                  ),
                                  const Text(
                                    'Inclina el teléfono hacia atrás para subir',
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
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
        semanticFormatterCallback: (value) =>
            orientationFloors[value.round()].name,
        onChanged: (value) {
          _selectionTimer?.cancel();
          _selectionGeneration++;

          _viewModel.setFloor(value.round());

          setState(() {
            _selectedZone = null;
          });
        },
      );
}