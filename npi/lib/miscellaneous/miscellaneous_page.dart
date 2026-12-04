// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questa pagina coordina la navigazione e apre le informazioni dei servizi.
import 'package:flutter/material.dart';

import 'data/service_catalog.dart';
import 'models/gesture_snapshot.dart';
import 'models/service_option.dart';
import 'widgets/comedor_view.dart';
import 'widgets/miscellaneous_home_view.dart';
import 'widgets/service_details_dialog.dart';

class MiscellaneousPage extends StatefulWidget {
  const MiscellaneousPage({super.key});

  @override
  State<MiscellaneousPage> createState() => _MiscellaneousPageState();
}

class _MiscellaneousPageState extends State<MiscellaneousPage> {
  final PageController _pageController = PageController();
  final GestureSnapshot _gestureSnapshot = GestureSnapshot.mock;
  int _currentPage = 0;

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
      _navigateToPage(1);
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) => ServiceDetailsDialog(service: service),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (page) => setState(() => _currentPage = page),
        children: [
          MiscellaneousHomeView(
            services: serviceCatalog,
            gestureSnapshot: _gestureSnapshot,
            onServiceSelected: _onServiceSelected,
            onPrevious: _currentPage == 0 ? null : () => _navigateToPage(0),
            onNext: _currentPage == 1 ? null : () => _navigateToPage(1),
          ),
          ComedorView(
            gestureSnapshot: _gestureSnapshot,
            onPrevious: _currentPage == 0 ? null : () => _navigateToPage(0),
            onNext: _currentPage == 1 ? null : () => _navigateToPage(1),
          ),
        ],
      ),
    );
  }
}
