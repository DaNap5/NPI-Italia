// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questa scheda visualizza un servizio e inoltra la selezione alla schermata principale.
import 'package:flutter/material.dart';

import '../../models/service_option.dart';

class ServiceCard extends StatelessWidget {
  final ServiceOption service;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
     color: Colors.transparent,
     borderRadius: BorderRadius.circular(27),
     child: InkWell(
       borderRadius: BorderRadius.circular(27),
       onTap: onTap,
       child: Ink(
         decoration: BoxDecoration(
           borderRadius: BorderRadius.circular(27),
           gradient: LinearGradient(
             begin: Alignment.topLeft,
             end: Alignment.bottomRight,
             colors: [
               service.accentColor.withValues(alpha: 0.55),
               service.accentColor.withValues(alpha: 0.3),
             ],
           ),
           border: Border.all(
             color: service.accentColor.withValues(alpha: 0.8),
             width: 1.5,
           ),
           boxShadow: [
             BoxShadow(
               color: service.accentColor.withValues(alpha: 0.23),
               blurRadius: 18,
               spreadRadius: 1,
              ),
           ],
         ),
         child: Padding(
           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
           child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               Expanded(
                 child: Image.asset(
                   service.imageAsset,
                   fit: BoxFit.contain,
                   semanticLabel: service.title,
                 ),
                ),
               const SizedBox(height: 5),
               Text(
                 service.title,
                 textAlign: TextAlign.center,
                 maxLines: 1,
                 overflow: TextOverflow.ellipsis,
                 style: const TextStyle(
                   color: Colors.white,
                   fontSize: 17,
                   fontWeight: FontWeight.w700,
                 ),
               ),
             ],
           ),
          ),
        ),
      ),
    );
  }
}