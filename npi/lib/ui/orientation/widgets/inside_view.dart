import 'package:flutter/material.dart';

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
  const InsideView({super.key});

  @override
  State<InsideView> createState() => _InsideViewState();
}

class _InsideViewState extends State<InsideView> {
  final _transformation = TransformationController();
  int _floorIndex = 1;
  bool _preloaded = false;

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
    _transformation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final floor = orientationFloors[_floorIndex];
    return Scaffold(
      appBar: AppBar(title: const Text('Vista superior de la ETSIIT')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ClipRect(
                child: InteractiveViewer(
                  transformationController: _transformation,
                  minScale: 1,
                  maxScale: 4,
                  child: SizedBox.expand(
                    child: Image.asset(
                      'assets/orientation/${floor.asset}',
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      semanticLabel: 'ETSIIT: planta ${floor.name}',
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Planta: ${floor.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: _floorIndex.toDouble(),
                    min: 0,
                    max: 6,
                    divisions: 6,
                    label: floor.name,
                    semanticFormatterCallback: (value) =>
                        orientationFloors[value.round()].name,
                    onChanged: (value) =>
                        setState(() => _floorIndex = value.round()),
                  ),
                  TextButton.icon(
                    onPressed: () => _transformation.value = Matrix4.identity(),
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
}
