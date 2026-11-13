import 'package:flutter/material.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/ui/orientation/view_models/directions_flow_view_model.dart';
import 'package:npi/ui/orientation/origin_map_page.dart';
import 'package:npi/ui/orientation/widgets/location_warning_overlay.dart';
import 'package:npi/ui/orientation/widgets/waypoint_guide.dart';

class DirectionsPage extends StatefulWidget {
  const DirectionsPage({
    super.key,
    this.initialDestination,
    this.locationRepository,
  });

  final DirectionsDestination? initialDestination;
  final LocationRepository? locationRepository;

  @override
  State<DirectionsPage> createState() => _DirectionsPageState();
}

class _DirectionsPageState extends State<DirectionsPage> {
  late final DirectionsFlowViewModel _viewModel = DirectionsFlowViewModel(
    locationRepository: widget.locationRepository,
    initialDestination: widget.initialDestination,
  );
  bool _locationWarningShown = false;
  OverlayEntry? _locationWarningEntry;

  @override
  void initState() {
    super.initState();
    if (widget.initialDestination != null) {
      _viewModel.checkLocation();
    }
  }

  @override
  void dispose() {
    _locationWarningEntry?.remove();
    _viewModel.dispose();
    super.dispose();
  }

  void _goBack() {
    if (widget.initialDestination != null) {
      Navigator.of(context).pop();
      return;
    }
    if (_viewModel.canGoBack) {
      _viewModel.goBack();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showLocationWarningIfNeeded() {
    if (!_viewModel.waypointLocationUnavailable) {
      _locationWarningShown = false;
      _locationWarningEntry?.remove();
      _locationWarningEntry = null;
      return;
    }
    if (_locationWarningShown || _locationWarningEntry != null) return;
    _locationWarningShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => LocationWarningOverlay(
          onDismissed: () {
            if (_locationWarningEntry == entry) {
              entry.remove();
              _locationWarningEntry = null;
            }
          },
        ),
      );
      _locationWarningEntry = entry;
      Overlay.of(context, rootOverlay: true).insert(entry);
    });
  }

  Future<void> _openOriginMap() async {
    final selected = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const OriginMapPage()));
    if (mounted && selected == true) _viewModel.startGuideFromClassroom();
  }

  Widget _qrOriginMock() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(
        'Escanea el QR de tu ubicación',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 24),
      Container(
        height: 280,
        alignment: Alignment.center,
        color: Colors.black,
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 96),
      ),
      const SizedBox(height: 24),
      OutlinedButton(
        onPressed: _viewModel.startGuideFromClassroom,
        child: const Text('Simular lectura de QR'),
      ),
    ],
  );

  Widget _choices(
    String question,
    List<({String label, VoidCallback onPressed})> options,
  ) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(question, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        for (final option in options) ...[
          OutlinedButton(
            onPressed: option.onPressed,
            child: Text(option.label),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _farFromFaculty() {
    final destination = switch (_viewModel.destination) {
      DirectionsDestination.auxiliaryBuilding => 'Edificio auxiliar',
      _ => 'ETSIIT',
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Parece que estás lejos de la ETSIIT',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.map_outlined),
          label: Text('Google Maps: $destination'),
        ),
      ],
    );
  }

  Widget _currentScreen() {
    return switch (_viewModel.stage) {
      DirectionsStage.destinationArea => _choices(
        '¿El sitio está dentro o fuera de la facultad?',
        [
          (
            label: 'Dentro de la facultad',
            onPressed: () => _viewModel.chooseDestinationArea(inside: true),
          ),
          (
            label: 'Fuera de la facultad',
            onPressed: () => _viewModel.chooseDestinationArea(inside: false),
          ),
        ],
      ),
      DirectionsStage.insideDestinations => _choices('¿A dónde vas?', [
        (label: 'Secretaría', onPressed: () {}),
        (label: 'Conserjería', onPressed: () {}),
        (label: 'Biblioteca', onPressed: () {}),
        (label: 'Cafetería', onPressed: () {}),
        (label: 'Comedor', onPressed: () {}),
        (
          label: 'Puerta de la facultad',
          onPressed: () {
            _viewModel.chooseFacultyEntrance();
            _viewModel.checkLocation();
          },
        ),
      ]),
      DirectionsStage.outsideDestinations => _choices('¿A dónde vas?', [
        (label: 'CSIRC', onPressed: () {}),
        (label: 'Facultad de Ciencias', onPressed: () {}),
        (
          label: 'Edificio auxiliar',
          onPressed: _viewModel.chooseAuxiliaryBuilding,
        ),
      ]),
      DirectionsStage.entranceChoice => _choices(
        'Ve a la entrada principal de la facultad',
        [
          (
            label: 'Ya estoy en la Entrada',
            onPressed: _viewModel.startGuideFromEntrance,
          ),
          (label: 'Llévame a la Entrada', onPressed: _viewModel.checkLocation),
        ],
      ),
      DirectionsStage.checkingLocation => const Center(
        child: CircularProgressIndicator(
          semanticsLabel: 'Comprobando ubicación',
        ),
      ),
      DirectionsStage.locationUnavailable => _choices('¿Dónde estás?', [
        (
          label: 'Estoy en la ETSIIT',
          onPressed: () => _viewModel.chooseManualLocation(near: true),
        ),
        (
          label: 'Estoy lejos de la ETSIIT',
          onPressed: () => _viewModel.chooseManualLocation(near: false),
        ),
      ]),
      DirectionsStage.farFromFaculty => _farFromFaculty(),
      DirectionsStage.suggestedOrigin => _choices('¿Estás en el aula 2.7?', [
        (label: 'Sí', onPressed: _viewModel.startGuideFromClassroom),
        (label: 'No', onPressed: _viewModel.chooseOriginMethod),
      ]),
      DirectionsStage.originMethod => _choices(
        '¿Cómo quieres indicar tu origen?',
        [
          (label: 'Escanear un QR', onPressed: _viewModel.chooseQrOrigin),
          (label: 'Seleccionar en el mapa', onPressed: _openOriginMap),
        ],
      ),
      DirectionsStage.qrOrigin => _qrOriginMock(),
      DirectionsStage.waypointGuide => WaypointGuide(
        waypoints: _viewModel.waypoints,
        currentIndex: _viewModel.waypointIndex,
        onPrevious: _viewModel.previousWaypoint,
        onNext: _viewModel.nextWaypoint,
        onHome: _goHome,
        distanceMeters: _viewModel.waypointDistanceMeters,
        waypointReached: _viewModel.waypointReached,
        automaticValidation: _viewModel.route != DirectionsRoute.indoor &&
            (_viewModel.route == DirectionsRoute.outdoor ||
                _viewModel.waypointIndex >=
                    DirectionsFlowViewModel.indoorWaypoints.length),
        locationUnavailable: _viewModel.waypointLocationUnavailable,
        trackedWaypointName: _viewModel.trackedWaypointName,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        _showLocationWarningIfNeeded();
        return PopScope(
        canPop: widget.initialDestination != null || !_viewModel.canGoBack,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _viewModel.canGoBack) _viewModel.goBack();
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Llévame a algún sitio'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Atrás',
              onPressed: _goBack,
            ),
            actions: _viewModel.stage == DirectionsStage.farFromFaculty
                ? [
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Volver a inicio',
                      onPressed: _goHome,
                    ),
                  ]
                : null,
          ),
          body: SafeArea(child: _currentScreen()),
        ),
        );
      },
    );
  }
}
