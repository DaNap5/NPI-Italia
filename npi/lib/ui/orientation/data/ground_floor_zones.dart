import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/models/map_zone.dart';

// Trial catalogue traced from the numbered user reference, not a full inventory.
// Each service has a continuous outline, crossing internal partitions.
// The circular stair core remains outside the classroom outline.
const groundFloorZones = <MapZone>[
  MapZone(
    id: 'hall',
    number: 1,
    name: 'Hall',
    color: Color(0xFF2988B8),
    marker: Offset(.377, .479),
    polygons: [
      [
        Offset(.331, .481),
        Offset(.348, .457),
        Offset(.372, .435),
        Offset(.395, .429),
        Offset(.421, .435),
        Offset(.447, .448),
        Offset(.451, .459),
        Offset(.433, .482),
        Offset(.410, .507),
        Offset(.395, .523),
        Offset(.390, .550),
        Offset(.375, .550),
        Offset(.357, .536),
        Offset(.343, .517),
        Offset(.334, .497),
      ],
    ],
  ),
  MapZone(
    id: 'secretaria',
    number: 2,
    name: 'Secretaría',
    color: Color(0xFFAD6BBA),
    marker: Offset(.455, .372),
    polygons: [
      [
        Offset(.421, .342),
        Offset(.452, .328),
        Offset(.482, .373),
        Offset(.510, .419),
        Offset(.480, .428),
        Offset(.460, .438),
        Offset(.450, .416),
        Offset(.429, .405),
        Offset(.397, .402),
        Offset(.414, .379),
        Offset(.428, .363),
      ],
    ],
  ),
  MapZone(
    id: 'aulas-0',
    number: 3,
    name: 'Aulas 0',
    color: Color(0xFF39956A),
    marker: Offset(.701, .395),
    polygons: [
      [
        Offset(.525, .254),
        Offset(.6, .180),
        Offset(.998, .75),
        Offset(.8, .73),
      ],
    ],
  ),
];
