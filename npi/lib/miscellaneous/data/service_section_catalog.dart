// Miscellanea visualizza sezioni universitarie e categorie informative senza autenticazione.
// Questo catalogo contiene le schede pubbliche di Asistencia, Transporte e Deporte.
import 'package:flutter/material.dart';

import '../models/service_section_category.dart';

const serviceSectionCatalog = <String, List<ServiceSectionCategory>>{
  'assistance': [
    ServiceSectionCategory(
      title: 'Secretaría',
      description:
          'Antes de ir a la secretaría de tu facultad, comprueba los trámites, plazos y documentos necesarios en los canales oficiales.',
      icon: Icons.account_balance_outlined,
      url: 'https://www.ugr.es/',
      actionLabel: 'Consultar UGR',
    ),
    ServiceSectionCategory(
      title: 'Primeros Pasos',
      description: 'Guía rápida para orientarte al llegar a la UGR.',
      details: [
        'Comprueba el campus, la facultad y el edificio antes de desplazarte.',
        'Revisa el calendario académico y los plazos publicados por tu centro.',
        'Configura eduroam con la guía oficial; puede requerir credenciales UGR.',
      ],
      icon: Icons.explore_outlined,
      url: 'https://www.ugr.es/',
      actionLabel: 'Abrir guía UGR',
    ),
    ServiceSectionCategory(
      title: 'Becas y SAE',
      description:
          'Consulta convocatorias de becas, ayudas y los servicios de orientación y apoyo al estudiante. Revisa siempre los requisitos y fechas vigentes.',
      icon: Icons.support_agent,
      url: 'https://www.ugr.es/universidad/servicios/sae',
      actionLabel: 'Abrir SAE',
    ),
    ServiceSectionCategory(
      title: 'Emergencias',
      description:
          'En una emergencia en España, llama al 112. Para incidencias no urgentes dentro del campus, contacta con la conserjería o el servicio responsable de tu centro.',
      icon: Icons.emergency_outlined,
      url: 'https://www.112.es/',
      actionLabel: 'Información de emergencias',
    ),
    ServiceSectionCategory(
      title: 'QR Guía',
      description:
          'Acceso informativo a recursos públicos de la universidad. El enlace se puede consultar sin iniciar sesión; no se genera ni se necesita un código QR para abrirlo.',
      icon: Icons.qr_code_2,
      url: 'https://www.ugr.es/',
      actionLabel: 'Abrir guía pública',
      isQrResource: true,
    ),
  ],
  'transport': [
    ServiceSectionCategory(
      title: 'Bus Urbano',
      description:
          'Consulta líneas, paradas y cambios del servicio antes de desplazarte. Comprueba el sentido del recorrido y la parada más cercana a tu campus.',
      icon: Icons.directions_bus_outlined,
      url:
          'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
      actionLabel: 'Abrir mapa de transporte',
    ),
    ServiceSectionCategory(
      title: 'Metro',
      description:
          'Planifica el trayecto con el mapa de transporte universitario y verifica en la fuente oficial las estaciones, horarios y posibles incidencias.',
      icon: Icons.tram_outlined,
      url:
          'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
      actionLabel: 'Consultar transporte',
    ),
    ServiceSectionCategory(
      title: 'Paradas',
      description:
          'Busca la parada próxima a tu facultad y confirma la dirección del recorrido. Los itinerarios pueden cambiar por obras o eventos.',
      icon: Icons.location_on_outlined,
      url:
          'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
      actionLabel: 'Localizar paradas',
    ),
    ServiceSectionCategory(
      title: 'Bono Estudiante',
      description:
          'Antes de comprar un abono, revisa en el operador vigente los requisitos, zonas, precio y periodo de validez. Las condiciones pueden cambiar.',
      icon: Icons.credit_card_outlined,
      url:
          'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
      actionLabel: 'Consultar opciones',
    ),
    ServiceSectionCategory(
      title: 'QR Mapa',
      description:
          'Abre el mapa público de transporte recomendado para estudiantes. La consulta del enlace no requiere iniciar sesión.',
      icon: Icons.qr_code_2,
      url:
          'https://internacional.ugr.es/estudiantes/servicios-recursos/mapa-transporte',
      actionLabel: 'Abrir mapa público',
      isQrResource: true,
    ),
  ],
  'sport': [
    ServiceSectionCategory(
      title: 'Instalaciones',
      description:
          'Consulta las instalaciones deportivas de la UGR y confirma la ubicación, los servicios disponibles y las condiciones de acceso antes de desplazarte.',
      icon: Icons.stadium_outlined,
      url: 'https://deportes.ugr.es/instalaciones',
      actionLabel: 'Ver instalaciones',
    ),
    ServiceSectionCategory(
      title: 'Pistas Libres',
      description:
          'Comprueba la disponibilidad y las normas de reserva de cada pista en la información oficial. La disponibilidad puede variar durante el curso.',
      icon: Icons.sports_tennis_outlined,
      url: 'https://deportes.ugr.es/instalaciones',
      actionLabel: 'Consultar pistas',
    ),
    ServiceSectionCategory(
      title: 'Gym UGR',
      description:
          'Revisa las actividades, modalidades de acceso y condiciones de uso de los espacios deportivos universitarios.',
      icon: Icons.fitness_center,
      url: 'https://deportes.ugr.es/actividades',
      actionLabel: 'Ver actividades',
    ),
    ServiceSectionCategory(
      title: 'Horarios',
      description:
          'Consulta los horarios actualizados de cada instalación antes de ir. Pueden cambiar según el centro, la actividad y el calendario académico.',
      icon: Icons.schedule_outlined,
      url: 'https://deportes.ugr.es/',
      actionLabel: 'Consultar horarios',
    ),
    ServiceSectionCategory(
      title: 'QR Deporte',
      description:
          'Acceso público a la información deportiva de la universidad. Puedes abrir el enlace sin iniciar sesión; no se genera ni se necesita un código QR.',
      icon: Icons.qr_code_2,
      url: 'https://deportes.ugr.es/instalaciones',
      actionLabel: 'Abrir información deportiva',
      isQrResource: true,
    ),
  ],
};
