import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/service_section_category.dart';

typedef ServiceCategoryList = List<ServiceSectionCategory>;
typedef ServiceSectionMap = Map<String, ServiceCategoryList>;

ServiceCategoryList? findCategoriesForService(
  ServiceSectionMap catalog,
  String serviceId,
) {
  final direct = catalog[serviceId];
  if (direct != null && direct.isNotEmpty) return direct;

  final normalized = serviceId.toLowerCase().trim();
  const aliases = <String, List<String>>{
    'asistencia': ['asistencia', 'support', 'assistance', 'atencion'],
    'support': ['asistencia', 'support', 'assistance', 'atencion'],
    'assistance': ['asistencia', 'support', 'assistance', 'atencion'],
    'transporte': ['transporte', 'transport', 'mobility', 'movilidad'],
    'transport': ['transporte', 'transport', 'mobility', 'movilidad'],
    'deporte': ['deporte', 'deportes', 'sports', 'sport'],
    'deportes': ['deporte', 'deportes', 'sports', 'sport'],
    'sports': ['deporte', 'deportes', 'sports', 'sport'],
    'sport': ['deporte', 'deportes', 'sports', 'sport'],
  };

  final candidates = aliases[normalized] ?? <String>[normalized];
  for (final key in candidates) {
    final found = catalog[key];
    if (found != null && found.isNotEmpty) return found;
  }
  return null;
}

class ServiceSectionRepository {
  static const String assetPath =
      'lib/miscellaneous/assets/service_sections.json';

  static ServiceSectionMap? _cached;

  static Future<ServiceSectionMap> loadFromAsset() async {
    if (_cached != null) return _cached!;

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    final parsed = <String, ServiceCategoryList>{};

    if (decoded is Map) {
      for (final entry in decoded.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (value is List) {
          final categories = <ServiceSectionCategory>[];
          for (final item in value) {
            if (item is Map) {
              categories.add(
                ServiceSectionCategory.fromJson(
                  Map<String, Object?>.from(item),
                ),
              );
            }
          }
          parsed[key] = List<ServiceSectionCategory>.unmodifiable(categories);
        }
      }
    }

    _cached = parsed;
    return parsed;
  }
}

const ServiceSectionMap serviceSectionCatalog = {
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
      title: 'Sala de Estudio',
      description:
          'Validación instantánea de tu TUI para desbloquear el acceso a la Sala de Estudiantes ETSIIT.',
      icon: Icons.meeting_room_rounded,
      isQrResource: true,
      url: 'https://etsiit.ugr.es/la-escuela/instalaciones',
      actionLabel: 'Instalaciones ETSIIT',
      items: [
        ServiceSectionItem(
          title: 'Activación TUI · Sala de Estudiantes',
          subtitle:
              'Escanea tu Tarjeta Universitaria Inteligente (TUI) aquí para habilitar el acceso sin acudir al punto de validación físico.',
          schedule: 'Lunes a viernes · 08:00 – 21:30 (ampliado en exámenes)',
          location: 'Sala de Estudiantes · Edificio Principal ETSIIT',
          contact: 'Lector Contactless TUI / TUI Virtual UGR',
          tip: 'Acerca tu TUI al lector del tótem o pulsa Simular lectura TUI para activar tu acceso al instante.',
          icon: Icons.credit_card_rounded,
          url: 'https://etsiit.ugr.es/la-escuela/instalaciones',
          actionLabel: 'Verificar estado en web ETSIIT',
          isTuiActivation: true,
        ),
        ServiceSectionItem(
          title: 'Normas y Aforo · Sala de Estudio',
          subtitle:
              'Condiciones de acceso con TUI activada, zonas de silencio y disponibilidad de puestos individuales.',
          schedule: 'Acceso libre con TUI validada en horario lectivo',
          location: 'Planta Baja / Semisótano · ETSIIT Campus Aynadamar',
          contact: 'etsiit.ugr.es · Delegación DEIIT',
          tip: 'Una vez validada tu TUI en este tótem, podrás abrir directamente la puerta de la sala.',
          icon: Icons.meeting_room_rounded,
          url: 'https://etsiit.ugr.es/la-escuela/instalaciones',
          actionLabel: 'Consultar instalaciones',
        ),
      ],
    ),
    ServiceSectionCategory(
      title: 'Secretaría',
      description:
          'Trámites académicos, certificados y atención administrativa en la ETSIIT.',
      icon: Icons.support_agent_rounded,
      isQrResource: true,
      url: 'https://etsiit.ugr.es/la-escuela/secretaria',
      actionLabel: 'Secretaría ETSIIT',
      items: [
        ServiceSectionItem(
          title: 'Secretaría Administrativa ETSIIT',
          subtitle:
              'Matrícula, certificados académicos, convalidaciones y traslado de expediente.',
          schedule: 'Lunes a viernes · 09:00 – 14:00',
          location: 'Planta Baja · Edificio Principal ETSIIT',
          contact: 'secretariaetsiit@ugr.es · 958 24 28 02',
          tip: 'Acude con tu TUI o DNI en vigor para agilizar cualquier gestión presencial.',
          icon: Icons.badge_outlined,
          url: 'https://etsiit.ugr.es/la-escuela/secretaria',
          actionLabel: 'Web Secretaría ETSIIT',
        ),
        ServiceSectionItem(
          title: 'Sede Electrónica UGR',
          subtitle:
              'Solicitudes generales, certificados digitales y consulta de expediente sin colas.',
          schedule: 'Disponible 24/7 online',
          location: 'Acceso web institucional UGR',
          contact: 'sede.ugr.es',
          tip: 'Escanea el QR para continuar el trámite directamente desde tu móvil.',
          icon: Icons.language_rounded,
          url: 'https://sede.ugr.es',
          actionLabel: 'Abrir Sede Electrónica',
        ),
      ],
    ),
    ServiceSectionCategory(
      title: 'Wi-Fi y TIC',
      description:
          'Conexión inalámbrica eduroam, VPN institucional y soporte informático UGR.',
      icon: Icons.wifi_rounded,
      isQrResource: true,
      url: 'https://csirc.ugr.es/informatica/red/eduroam',
      actionLabel: 'Guía eduroam UGR',
      items: [
        ServiceSectionItem(
          title: 'Red Wi-Fi eduroam (ETSIIT)',
          subtitle:
              'Cobertura inalámbrica gratuita en aulas, biblioteca y zonas comunes de la Escuela.',
          schedule: 'Disponible 24/7',
          location: 'Todo el recinto ETSIIT · Campus Aynadamar',
          contact: 'Red: eduroam · Usuario: correo@correo.ugr.es',
          tip: 'Usa tu cuenta institucional completa (@correo.ugr.es) y tu clave de Acceso Identificado.',
          icon: Icons.wifi_rounded,
          url: 'https://csirc.ugr.es/informatica/red/eduroam',
          actionLabel: 'Configurar eduroam',
        ),
        ServiceSectionItem(
          title: 'Soporte TIC y VPN (CSIRC UGR)',
          subtitle:
              'Asistencia técnica para cuentas UGR, acceso remoto VPN y software académico.',
          schedule: 'Lunes a viernes · 08:30 – 20:30',
          location: 'Centro de Servicios Informáticos · UGR',
          contact: 'csirc.ugr.es · Atención telemática',
          tip: 'Con la VPN UGR puedes acceder a recursos internos y bibliotecas digitales desde casa.',
          icon: Icons.devices_rounded,
          url: 'https://csirc.ugr.es',
          actionLabel: 'Portal CSIRC UGR',
        ),
      ],
    ),
    ServiceSectionCategory(
      title: 'Estudiantes',
      description:
          'Representación estudiantil DEIIT y orientación académica para grados ETSIIT.',
      icon: Icons.groups_rounded,
      isQrResource: true,
      url: 'https://deiit.ugr.es',
      actionLabel: 'Web DEIIT',
      items: [
        ServiceSectionItem(
          title: 'DEIIT · Delegación de Estudiantes',
          subtitle:
              'Representación de Informática y Telecomunicación, asesoría académica y actividades.',
          schedule: 'Horario lectivo (consultar despacho DEIIT)',
          location: 'Edificio ETSIIT · Campus Aynadamar',
          contact: 'deiit.ugr.es · Delegación ETSIIT',
          tip: 'Punto de contacto directo para dudas sobre normativa, exámenes y representación.',
          icon: Icons.groups_rounded,
          url: 'https://deiit.ugr.es',
          actionLabel: 'Visitar DEIIT',
        ),
        ServiceSectionItem(
          title: 'Plan de Acción Tutorial (PAT)',
          subtitle:
              'Acompañamiento entre estudiantes veteranos y de nuevo ingreso en la Escuela.',
          schedule: 'Todo el curso académico',
          location: 'ETSIIT · Universidad de Granada',
          contact: 'etsiit.ugr.es',
          tip: 'Orientación práctica sobre asignaturas, itinerarios, prácticas y movilidad.',
          icon: Icons.school_rounded,
          url: 'https://etsiit.ugr.es',
          actionLabel: 'Info académica ETSIIT',
        ),
      ],
    ),
  ],
  'transport': [
    ServiceSectionCategory(
      title: 'Autobús Urbano',
      description:
          'Líneas urbanas que conectan la ETSIIT y el Campus Aynadamar con Granada.',
      icon: Icons.directions_bus_rounded,
      isQrResource: true,
      url: 'https://www.transportesrober.com',
      actionLabel: 'Horarios Bus Granada',
      items: [
        ServiceSectionItem(
          title: 'Líneas Universitarias U1 y U2',
          subtitle:
              'Conexión directa del Campus Aynadamar (ETSIIT) con Cartuja, Fuentenueva y Centro.',
          schedule: 'Lunes a viernes lectivos · Cada 10–15 min',
          location: 'C/ Periodista Daniel Saucedo Aranda (junto a ETSIIT)',
          contact: 'Transporte Urbano de Granada',
          tip: 'La línea U2 enlaza directamente Campus Aynadamar con Campus Fuentenueva.',
          icon: Icons.directions_bus_rounded,
          url: 'https://www.transportesrober.com',
          actionLabel: 'Ver líneas U1 y U2',
        ),
        ServiceSectionItem(
          title: 'Líneas Regulares 33 y N5',
          subtitle:
              'Enlace desde Avenida Juan Pablo II hacia Gran Vía, Centro y Estación de Autobuses.',
          schedule: 'Diario · 06:30 – 23:30 (N5 servicio nocturno)',
          location: 'Avda. Juan Pablo II / Cerrillo de Maracena',
          contact: 'Red Urbana Granada · Credibús / Carné UGR',
          tip: 'Transbordo gratuito durante 60 minutos con tarjeta Credibús o tarjeta universitaria.',
          icon: Icons.departure_board_rounded,
          url: 'https://www.transportesrober.com',
          actionLabel: 'Consultar paradas',
        ),
      ],
    ),
    ServiceSectionCategory(
      title: 'Metro Granada',
      description:
          'Paradas del Metropolitano de Granada cercanas al Campus Aynadamar.',
      icon: Icons.tram_rounded,
      isQrResource: true,
      url: 'https://metropolitanogranada.es',
      actionLabel: 'Metro de Granada',
      items: [
        ServiceSectionItem(
          title: 'Parada Villarejo / Estación de Autobuses',
          subtitle:
              'Acceso a la Línea 1 (Albolote – Armilla) con conexión hacia Méndez Núñez y PTS.',
          schedule: 'Dom–Jue 06:30–23:00 · Vie–Sáb hasta 02:00',
          location: 'Avda. Juan Pablo II (a 8–10 min a pie desde ETSIIT)',
          contact: 'Metropolitano de Granada · Línea 1',
          tip: 'Ideal para conectar con Fuentenueva (parada Méndez Núñez) en pocos minutos.',
          icon: Icons.tram_rounded,
          url: 'https://metropolitanogranada.es',
          actionLabel: 'Horarios Metro Granada',
        ),
        ServiceSectionItem(
          title: 'Parada Cerrillo Maracena',
          subtitle:
              'Enlace norte del Metro de Granada hacia Maracena, Albolote y centro urbano.',
          schedule: 'Diario · Frecuencia 7–10 min en hora punta',
          location: 'Zona Cerrillo de Maracena (a 10 min a pie)',
          contact: 'Consorcio de Transporte Metropolitano',
          tip: 'Puedes usar la tarjeta verde del Consorcio con transbordo integrado en bus.',
          icon: Icons.train_rounded,
          url: 'https://metropolitanogranada.es',
          actionLabel: 'Plano de línea Metro',
        ),
      ],
    ),
  ],
  'sport': [
    ServiceSectionCategory(
      title: 'Competiciones ETSIIT',
      description:
          'Torneos del Día de la Escuela y participación deportiva de los estudiantes ETSIIT.',
      icon: Icons.emoji_events_rounded,
      isQrResource: true,
      url: 'https://etsiit.ugr.es',
      actionLabel: 'Actividades ETSIIT',
      items: [
        ServiceSectionItem(
          title: 'Torneos Día de la Escuela (ETSIIT)',
          subtitle:
              'Competiciones tradicionales de la ETSIIT: torneo de ajedrez, videojuegos y deporte.',
          schedule: 'Convocatoria anual · Inscripción abierta en la Escuela',
          location: 'ETSIIT · Campus Aynadamar',
          contact: 'etsiit.ugr.es · Organización Día de la Escuela',
          tip: 'Consulta las bases y fechas de inscripción en la web oficial de la ETSIIT.',
          icon: Icons.emoji_events_rounded,
          url: 'https://etsiit.ugr.es',
          actionLabel: 'Web oficial ETSIIT',
        ),
        ServiceSectionItem(
          title: 'Trofeo Rector y Equipos ETSIIT',
          subtitle:
              'Competiciones internas entre centros de la Universidad de Granada durante el curso.',
          schedule: 'Fase de grupos octubre – marzo',
          location: 'Instalaciones Deportivas UGR',
          contact: 'deportes.ugr.es',
          tip: 'Abierto a estudiantes matriculados en cualquier grado o máster de la ETSIIT.',
          icon: Icons.sports_soccer_rounded,
          url: 'https://deportes.ugr.es',
          actionLabel: 'Competiciones UGR',
        ),
      ],
    ),
    ServiceSectionCategory(
      title: 'Pabellón y CAD UGR',
      description:
          'Acceso al pabellón deportivo y servicios del Centro de Actividades Deportivas UGR.',
      icon: Icons.sports_basketball_rounded,
      isQrResource: true,
      url: 'https://deportes.ugr.es',
      actionLabel: 'Portal CAD UGR',
      items: [
        ServiceSectionItem(
          title: 'Pabellón Deportivo y Reserva de Pistas',
          subtitle:
              'Consulta de disponibilidad y reserva de espacios deportivos para la comunidad UGR.',
          schedule: 'Lunes a viernes · 09:00 – 22:00',
          location: 'Campus Universitario UGR (Fuentenueva / Cartuja)',
          contact: 'deportes.ugr.es',
          tip: 'Escanea el QR para consultar horarios disponibles desde tu móvil.',
          icon: Icons.sports_basketball_rounded,
          url: 'https://deportes.ugr.es',
          actionLabel: 'Reservas CAD UGR',
        ),
        ServiceSectionItem(
          title: 'Centro de Actividades Deportivas (CAD UGR)',
          subtitle:
              'Oferta deportiva universitaria, alta deportiva y reconocimiento de créditos ECTS.',
          schedule: 'Atención online y presencial L–V',
          location: 'Paseo Profesor Juan Ossorio · Fuentenueva',
          contact: 'cad@ugr.es · 958 24 09 56',
          tip: 'Tarifas reducidas presentando tu acreditación como estudiante de la UGR.',
          icon: Icons.fitness_center_rounded,
          url: 'https://deportes.ugr.es',
          actionLabel: 'Abrir portal CAD',
        ),
      ],
    ),
  ],
};
