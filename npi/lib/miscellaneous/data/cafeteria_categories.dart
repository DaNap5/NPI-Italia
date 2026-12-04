// Miscellanea definisce i contenuti informativi pubblici del Comedor.
// La prima categoria è Tostadas, mostrata selezionata all'apertura.
import 'package:flutter/material.dart';

import '../models/service_section_category.dart';

const cafeteriaCategories = <ServiceSectionCategory>[
  ServiceSectionCategory(
    title: 'Tostadas',
    description:
        'Consulta las variedades disponibles en el comedor. Ingredientes, alérgenos y precios pueden variar; confirma los detalles en el punto de servicio.',
    icon: Icons.breakfast_dining,
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    actionLabel: 'Información oficial',
  ),
  ServiceSectionCategory(
    title: 'Bocadillos',
    description:
        'Revisa las opciones de bocadillos disponibles y pregunta por los ingredientes y alérgenos antes de pedir.',
    icon: Icons.lunch_dining,
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    actionLabel: 'Información oficial',
  ),
  ServiceSectionCategory(
    title: 'Pizza',
    description:
        'Consulta la oferta del día y la disponibilidad en el comedor. La variedad y el horario de servicio pueden cambiar.',
    icon: Icons.local_pizza,
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    actionLabel: 'Información oficial',
  ),
  ServiceSectionCategory(
    title: 'Bebidas',
    description:
        'Consulta las bebidas disponibles en el punto de servicio y verifica allí los ingredientes y alérgenos.',
    icon: Icons.local_drink,
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    actionLabel: 'Información oficial',
  ),
  ServiceSectionCategory(
    title: 'Desayuno',
    description:
        'Consulta las opciones y el horario de desayuno del comedor que vayas a visitar; la disponibilidad puede variar entre centros.',
    icon: Icons.coffee,
    url:
        'https://www.ugr.es/info/perfiles/personal/vive-ugr/comedores-universitarios',
    actionLabel: 'Información oficial',
  ),
];
