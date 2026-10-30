import 'package:flutter/material.dart';
import 'package:npi/data/repositories/location_repository.dart';
import 'package:npi/data/services/location_service.dart';
import 'package:npi/ui/orientation/view_models/orientation_view_model.dart';

class OrientationPage extends StatefulWidget {
  final String? username;
  final OrientationViewModel? viewModel;

  const OrientationPage({super.key, required this.username, this.viewModel});

  @override
  State<OrientationPage> createState() => _OrientationPageState();
}

class _OrientationPageState extends State<OrientationPage> {
  late final OrientationViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        OrientationViewModel(LocationRepository(LocationService()));
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orientación')),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, child) => _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.location_on_outlined, size: 72),
        const SizedBox(height: 16),
        const Text(
          'Distancia a la ETSIIT',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildStatusContent(),
      ],
    );
  }

  Widget _buildStatusContent() {
    switch (_viewModel.status) {
      case OrientationStatus.idle:
        return _messageWithAction(
          'Pulsa el botón para calcular tu distancia a la ETSIIT.',
          'Actualizar distancia',
        );
      case OrientationStatus.loading:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Calculando la distancia…', textAlign: TextAlign.center),
          ],
        );
      case OrientationStatus.success:
        return _successContent();
      case OrientationStatus.unavailable:
        return _messageWithAction(
          'No se ha podido obtener tu ubicación.\n'
              'Comprueba que la ubicación y los permisos estén activados.',
          'Reintentar',
        );
      case OrientationStatus.error:
        return _messageWithAction(
          'Ha ocurrido un error al calcular la distancia.',
          'Reintentar',
        );
    }
  }

  Widget _successContent() {
    final distanceMeters = _viewModel.distanceMeters!;
    final proximity = _proximityMessage(_viewModel.proximityState);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Estás a', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          '${distanceMeters.round()} metros',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('de la ETSIIT.', textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text(
          proximity.$1,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(proximity.$2, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        _refreshButton('Actualizar distancia'),
      ],
    );
  }

  (String, String) _proximityMessage(ProximityState proximityState) {
    switch (proximityState) {
      case ProximityState.inside:
        return (
          'Dentro de la ETSIIT',
          'Se considera dentro cuando estás a 180 metros o menos.',
        );
      case ProximityState.near:
        return (
          'Cerca de la ETSIIT',
          'Se considera cerca cuando estás a más de 180 metros y hasta 1.500 metros.',
        );
      case ProximityState.far:
        return (
          'Lejos de la ETSIIT',
          'Se considera lejos cuando estás a más de 1.500 metros.',
        );
    }
  }

  Widget _messageWithAction(String message, String buttonLabel) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        _refreshButton(buttonLabel),
      ],
    );
  }

  Widget _refreshButton(String label) {
    return FilledButton.icon(
      onPressed: _viewModel.refreshDistance,
      icon: const Icon(Icons.refresh),
      label: Text(label),
    );
  }
}
