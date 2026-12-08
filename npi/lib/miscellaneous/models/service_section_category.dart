import 'package:flutter/material.dart';
import 'package:npi/miscellaneous/widgets/transport_map_flip_card.dart';

class ServiceSectionItem {
  final String title;
  final String subtitle;
  final String schedule;
  final String location;
  final String contact;
  final String tip;
  final IconData icon;
  final String? url;
  final String actionLabel;
  final bool isTuiActivation;
  final List<BusStopPin> busStops;
  final List<BusScheduleRow> busSchedules;

  const ServiceSectionItem({
    required this.title,
    required this.subtitle,
    required this.schedule,
    required this.location,
    required this.contact,
    required this.tip,
    required this.icon,
    this.url,
    this.actionLabel = 'Más información',
    this.isTuiActivation = false,
    this.busStops = const [],
    this.busSchedules = const [],
  });

  factory ServiceSectionItem.fromJson(Map<String, Object?> json) {
    final rawStops = json['busStops'];
    final parsedStops = <BusStopPin>[];
    if (rawStops is List) {
      for (final entry in rawStops) {
        if (entry is Map) {
          parsedStops.add(
            BusStopPin.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    final rawSchedules = json['busSchedules'];
    final parsedSchedules = <BusScheduleRow>[];
    if (rawSchedules is List) {
      for (final entry in rawSchedules) {
        if (entry is Map) {
          parsedSchedules.add(
            BusScheduleRow.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    return ServiceSectionItem(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      location: json['location'] as String? ?? '',
      contact: json['contact'] as String? ?? '',
      tip: json['tip'] as String? ?? '',
      icon: _iconFromName(json['icon'] as String?),
      url: json['url'] as String?,
      actionLabel: json['actionLabel'] as String? ?? 'Más información',
      isTuiActivation: json['isTuiActivation'] as bool? ?? false,
      busStops: List<BusStopPin>.unmodifiable(parsedStops),
      busSchedules: List<BusScheduleRow>.unmodifiable(parsedSchedules),
    );
  }
}

class ServiceSectionCategory {
  final String title;
  final String description;
  final IconData icon;
  final bool isQrResource;
  final String? url;
  final String actionLabel;
  final List<ServiceSectionItem> items;

  const ServiceSectionCategory({
    required this.title,
    required this.description,
    required this.icon,
    this.isQrResource = false,
    this.url,
    this.actionLabel = 'Información oficial',
    this.items = const [],
  });

  factory ServiceSectionCategory.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'];
    final parsedItems = <ServiceSectionItem>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map) {
          parsedItems.add(
            ServiceSectionItem.fromJson(Map<String, Object?>.from(entry)),
          );
        }
      }
    }

    return ServiceSectionCategory(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: _iconFromName(json['icon'] as String?),
      isQrResource: json['isQrResource'] as bool? ?? false,
      url: json['url'] as String?,
      actionLabel: json['actionLabel'] as String? ?? 'Información oficial',
      items: List<ServiceSectionItem>.unmodifiable(parsedItems),
    );
  }
}

IconData _iconFromName(String? name) {
  switch (name) {
    case 'support_agent':
      return Icons.support_agent_rounded;
    case 'badge':
      return Icons.badge_outlined;
    case 'credit_card':
      return Icons.credit_card_rounded;
    case 'meeting_room':
      return Icons.meeting_room_rounded;
    case 'verified_user':
      return Icons.verified_user_rounded;
    case 'language':
      return Icons.language_rounded;
    case 'wifi':
      return Icons.wifi_rounded;
    case 'devices':
      return Icons.devices_rounded;
    case 'groups':
      return Icons.groups_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'directions_bus':
      return Icons.directions_bus_rounded;
    case 'departure_board':
      return Icons.departure_board_rounded;
    case 'tram':
      return Icons.tram_rounded;
    case 'train':
      return Icons.train_rounded;
    case 'emoji_events':
      return Icons.emoji_events_rounded;
    case 'sports_soccer':
      return Icons.sports_soccer_rounded;
    case 'sports_basketball':
      return Icons.sports_basketball_rounded;
    case 'fitness_center':
      return Icons.fitness_center_rounded;
    default:
      return Icons.info_outline_rounded;
  }
}
