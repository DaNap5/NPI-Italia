// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questa pagina coordina la navigazione e apre le informazioni dei servizi.
import 'package:flutter/material.dart';

import 'data/service_catalog.dart';
import 'data/service_section_catalog.dart';
import 'models/gesture_snapshot.dart';
import 'models/service_option.dart';
import 'widgets/comedor_view.dart';
import 'widgets/miscellaneous_home_view.dart';
import 'widgets/service_details_dialog.dart';
import 'widgets/service_section_view.dart';

class MiscellaneousPage extends StatefulWidget {
  const MiscellaneousPage({super.key});

  @override
  State<MiscellaneousPage> createState() => _MiscellaneousPageState();
}

class _MiscellaneousPageState extends State<MiscellaneousPage> {
  final PageController _pageController = PageController();
  GestureSnapshot _gestureSnapshot = GestureSnapshot.mock;
  int _currentPage = 0;
  int _sectionVisitVersion = 0;

  List<ServiceOption> get _sectionServices => serviceCatalog
      .where(
        (service) =>
            service.id != 'cafeteria' &&
            serviceSectionCatalog.containsKey(service.id),
      )
      .toList(growable: false);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _onServiceSelected(ServiceOption service) {
    if (service.id == 'cafeteria') {
      setState(() {
        _gestureSnapshot = GestureSnapshot.mock;
        _sectionVisitVersion++;
      });
      _navigateToPage(1);
      return;
    }

    final sectionIndex = _sectionServices.indexWhere(
      (section) => section.id == service.id,
    );
    if (sectionIndex >= 0) {
      setState(() {
        _gestureSnapshot = GestureSnapshot.mock;
        _sectionVisitVersion++;
      });
      _navigateToPage(sectionIndex + 2);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) => ServiceDetailsDialog(service: service),
    );
  }

  void _returnToHome() {
    setState(() => _gestureSnapshot = GestureSnapshot.mock);
    _navigateToPage(0);
  }

  void _returnHomeWithGesture() {
    setState(() => _gestureSnapshot = GestureSnapshot.returnGestureMock);
    _navigateToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    final sectionServices = _sectionServices;
    final lastPageIndex = sectionServices.length + 1;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (page) => setState(() => _currentPage = page),
        children: [
          MiscellaneousHomeView(
            services: serviceCatalog,
            onServiceSelected: _onServiceSelected,
            onPrevious: _currentPage == 0
                ? null
                : () => _navigateToPage(_currentPage - 1),
            onNext: _currentPage == lastPageIndex
                ? null
                : () => _navigateToPage(_currentPage + 1),
          ),
          ComedorView(
            key: ValueKey('cafeteria-$_sectionVisitVersion'),
            gestureSnapshot: _gestureSnapshot,
            onPrevious: _currentPage == 0
                ? null
                : () => _navigateToPage(_currentPage - 1),
            onNext: _currentPage == lastPageIndex
                ? null
                : () => _navigateToPage(_currentPage + 1),
            onReturnToHome: _returnToHome,
            onMockReturnGesture: _returnHomeWithGesture,
          ),
          for (final service in sectionServices)
            ServiceSectionView(
              key: ValueKey('${service.id}-$_sectionVisitVersion'),
              service: service,
              categories: serviceSectionCatalog[service.id]!,
              gestureSnapshot: _gestureSnapshot,
              onPrevious: _currentPage == 0
                  ? null
                  : () => _navigateToPage(_currentPage - 1),
              onNext: _currentPage == lastPageIndex
                  ? null
                  : () => _navigateToPage(_currentPage + 1),
              onReturnToHome: _returnToHome,
              onMockReturnGesture: _returnHomeWithGesture,
            ),
        ],
      ),
    );
  }
}
