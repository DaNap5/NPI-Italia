// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo catalogo contiene i dati e gli asset locali delle schede dei servizi.
import 'package:flutter/material.dart';

import '../models/service_option.dart';

const serviceCatalog = <ServiceOption>[
  ServiceOption(
    id: 'assistance',
    title: 'Asistencia',
    description:
        'Accede a información sobre becas, ayudas, orientación y otros servicios de apoyo al estudiante.',
    url: 'https://www.ugr.es/universidad/servicios/sae',
    imageAsset: 'lib/ui/miscellaneous/assets/service_assistance.png',
    accentColor: Color(0xFF4BE4A3),
  ),
  ServiceOption(
    id: 'cafeteria',
    title: 'Cafeteria',
    description:
        'Consulta las categorías disponibles en la cafetería universitaria.',
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    imageAsset: 'lib/ui/miscellaneous/assets/service_cafeteria.png',
    accentColor: Color(0xFFFFC45C),
  ),
  ServiceOption(
    id: 'transport',
    title: 'Transporte',
    description:
        'Encuentra información sobre las opciones de transporte público para desplazarte hasta la universidad.',
    url: 'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
    imageAsset: 'lib/ui/miscellaneous/assets/service_transport.png',
    accentColor: Color(0xFF39C4FF),
  ),
  ServiceOption(
    id: 'sport',
    title: 'Deporte',
    description:
        'Descubre las instalaciones, actividades y servicios deportivos que ofrece la universidad.',
    url: 'https://deportes.ugr.es/instalaciones',
    imageAsset: 'lib/ui/miscellaneous/assets/service_sport.png',
    accentColor: Color(0xFFC557FF),
  ),
];
