import 'dart:ui';

import '../../../main_screen/data/model/inspection_project.dart';
import 'tour_space.dart';

export 'tour_space.dart';

enum Severity { high, mid, low }

enum Outcome { open, fixed, notfixed, none, fresh }

enum Specialty { arch, str, elec, plumb, mech, moist, fire }

class Room {
  const Room({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.floorId,
    required this.bounds,
    required this.doors,
    required this.kind,
    this.panorama,
    this.tourSpace,
    this.spaceUid,
    this.area,
    this.ceilingHeight,
  });
  final String id, name, building, floor, floorId, kind;
  final String? panorama, spaceUid, area, ceilingHeight;
  final TourSpace? tourSpace;
  final Rect bounds;
  final List<String> doors;

  String get path => '$building › $floor › $name';
  bool get has360 =>
      (tourSpace?.has360 ?? false) ||
      (panorama != null && panorama!.isNotEmpty);
}

class Observation {
  const Observation({
    required this.code,
    required this.room,
    required this.specialty,
    required this.severity,
    required this.outcome,
    required this.title,
    required this.description,
    required this.recommendation,
    required this.position,
    required this.viewpoint,
    this.photo,
    this.point360,
    this.ticketId,
    this.specialtyId,
    this.specialtyLabel,
    this.severityLabel,
    this.severityColorHex,
    this.outcomeLabel,
    this.createdAt,
  });
  final String code, title, description, recommendation;
  final String? photo;
  final Room room;
  final Specialty specialty;
  final Severity severity;
  final Outcome outcome;
  // Both offsets are normalized. Position is relative to the room, viewpoint to the full panorama.
  final Offset position, viewpoint;
  final TicketPoint360? point360;
  final int? ticketId;
  final int? specialtyId;
  final String? specialtyLabel;
  final String? severityLabel;
  final String? severityColorHex;
  final String? outcomeLabel;
  final String? createdAt;

  String get specialtyKey =>
      specialtyId != null ? 'spec_$specialtyId' : specialty.name;
  Color? get serverSeverityColor => parseHexColor(severityColorHex);

  Offset get planPoint => Offset(
    room.bounds.left + position.dx * room.bounds.width,
    room.bounds.top + position.dy * room.bounds.height,
  );
}

class MetricCount {
  const MetricCount({required this.value, this.colorHex});

  final num value;
  final String? colorHex;

  int get intValue => value.round();
  Color? get color => parseHexColor(colorHex);

  factory MetricCount.fromJson(dynamic raw, String valueKey) {
    if (raw is num) return MetricCount(value: raw);
    if (raw is String) {
      return MetricCount(value: num.tryParse(raw.trim()) ?? 0);
    }
    if (raw is Map) {
      final dynamic rawValue = raw[valueKey] ?? raw['count'] ?? raw['value'];
      final parsed = rawValue is num
          ? rawValue
          : num.tryParse(rawValue?.toString().trim() ?? '') ?? 0;
      return MetricCount(
        value: parsed,
        colorHex: raw['degree_color']?.toString().trim(),
      );
    }
    return const MetricCount(value: 0);
  }
}

class TechnicalNotesSummary {
  const TechnicalNotesSummary({
    required this.totalObservations,
    required this.high,
    required this.medium,
    required this.low,
    required this.rectifiedRatio,
    required this.partiallyRectifiedRatio,
    required this.notRectifiedRatio,
  });

  final int totalObservations;
  final MetricCount high;
  final MetricCount medium;
  final MetricCount low;
  final MetricCount rectifiedRatio;
  final MetricCount partiallyRectifiedRatio;
  final MetricCount notRectifiedRatio;

  bool get hasRectificationStats =>
      rectifiedRatio.value > 0 ||
      partiallyRectifiedRatio.value > 0 ||
      notRectifiedRatio.value > 0;

  factory TechnicalNotesSummary.fromJson(Map<String, dynamic> json) {
    return TechnicalNotesSummary(
      totalObservations: _toInt(json['total_observations']),
      high: MetricCount.fromJson(
        json['high_severity_count'],
        'high_severity_count',
      ),
      medium: MetricCount.fromJson(
        json['medium_severity_count'],
        'medium_severity_count',
      ),
      low: MetricCount.fromJson(
        json['low_severity_count'],
        'low_severity_count',
      ),
      rectifiedRatio: MetricCount.fromJson(
        json['rectified_ratio'],
        'rectified_ratio',
      ),
      partiallyRectifiedRatio: MetricCount.fromJson(
        json['partially_rectified_ratio'],
        'partially_rectified_ratio',
      ),
      notRectifiedRatio: MetricCount.fromJson(
        json['not_rectified_ratio'],
        'not_rectified_ratio',
      ),
    );
  }
}

class SpaceNoteSummary {
  const SpaceNoteSummary({required this.spaceName, required this.totalTickets});

  final String spaceName;
  final int totalTickets;

  static SpaceNoteSummary? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = (raw['space_name'] ?? raw['name'])?.toString().trim();
    if (name == null || name.isEmpty) return null;
    return SpaceNoteSummary(
      spaceName: name,
      totalTickets: _toInt(raw['total_tickets'] ?? raw['count']),
    );
  }
}

class FloorNoteSummary {
  const FloorNoteSummary({
    required this.buildingName,
    required this.floorName,
    required this.totalObservations,
    this.spaces = const [],
  });

  final String buildingName;
  final String floorName;
  final int totalObservations;
  final List<SpaceNoteSummary> spaces;

  String get displayTitle =>
      [buildingName, floorName].where((part) => part.isNotEmpty).join(' · ');

  static FloorNoteSummary? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final building = (raw['building_name'] ?? '').toString().trim();
    final floor = (raw['floor_name'] ?? raw['name'] ?? '').toString().trim();
    if (building.isEmpty && floor.isEmpty) return null;
    final rawSpaces = raw['spaces'];
    final spaces = rawSpaces is List
        ? rawSpaces.map(SpaceNoteSummary.fromJson).nonNulls.toList()
        : const <SpaceNoteSummary>[];
    return FloorNoteSummary(
      buildingName: building,
      floorName: floor,
      totalObservations: _toInt(
        raw['total_observations'] ?? raw['total_tickets'] ?? raw['count'],
      ),
      spaces: spaces,
    );
  }
}

class DegreeBreakdown {
  const DegreeBreakdown({
    required this.degreeName,
    required this.totalTickets,
    required this.percentage,
    this.colorHex,
  });

  final String degreeName;
  final int totalTickets;
  final num percentage;
  final String? colorHex;

  Color? get color => parseHexColor(colorHex);

  static DegreeBreakdown? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name =
        (raw['degree_name'] ?? raw['confirmation_degree_name'] ?? raw['name'])
            ?.toString()
            .trim();
    if (name == null || name.isEmpty) return null;
    final rawPct = raw['percentage'];
    final pct = rawPct is num
        ? rawPct
        : num.tryParse(rawPct?.toString().trim() ?? '') ?? 0;
    return DegreeBreakdown(
      degreeName: name,
      totalTickets: _toInt(raw['total_tickets'] ?? raw['count']),
      percentage: pct,
      colorHex: (raw['degree_color'] ?? raw['color'])?.toString().trim(),
    );
  }
}

class SpecializationNoteSummary {
  const SpecializationNoteSummary({
    required this.specializationName,
    required this.totalTickets,
    required this.totalReportTypeTickets,
    required this.totalConfirmationTypeTickets,
    this.degrees = const [],
    this.confirmationDegrees = const [],
  });

  final String specializationName;
  final int totalTickets;
  final int totalReportTypeTickets;
  final int totalConfirmationTypeTickets;
  final List<DegreeBreakdown> degrees;
  final List<DegreeBreakdown> confirmationDegrees;

  static SpecializationNoteSummary? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = (raw['specialization_name'] ?? raw['name'])?.toString().trim();
    if (name == null || name.isEmpty) return null;
    final rawDegrees = raw['degrees'];
    final rawConfirmDegrees = raw['confirmation_degrees'];
    return SpecializationNoteSummary(
      specializationName: name,
      totalTickets: _toInt(raw['total_tickets'] ?? raw['count']),
      totalReportTypeTickets: _toInt(raw['total_report_type_tickets']),
      totalConfirmationTypeTickets: _toInt(
        raw['total_confirmation_type_tickets'],
      ),
      degrees: rawDegrees is List
          ? rawDegrees.map(DegreeBreakdown.fromJson).nonNulls.toList()
          : const [],
      confirmationDegrees: rawConfirmDegrees is List
          ? rawConfirmDegrees.map(DegreeBreakdown.fromJson).nonNulls.toList()
          : const [],
    );
  }
}

class LabeledTicketCount {
  const LabeledTicketCount({
    required this.label,
    required this.totalTickets,
    this.colorHex,
  });

  final String label;
  final int totalTickets;
  final String? colorHex;

  Color? get color => parseHexColor(colorHex);

  static LabeledTicketCount? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label =
        (raw['confirmation_degree_name'] ??
                raw['degree_name'] ??
                raw['name'] ??
                raw['label'])
            ?.toString()
            .trim();
    if (label == null || label.isEmpty) return null;
    return LabeledTicketCount(
      label: label,
      totalTickets: _toInt(raw['total_tickets'] ?? raw['count']),
      colorHex: (raw['degree_color'] ?? raw['color'])?.toString().trim(),
    );
  }
}

class TechnicalNotesDetails {
  const TechnicalNotesDetails({
    this.summaryOfFloor = const [],
    this.summaryOfSpecialization = const [],
    this.summaryOfDegree = const [],
    this.summaryOfConfirmationVisit = const [],
  });

  final List<FloorNoteSummary> summaryOfFloor;
  final List<SpecializationNoteSummary> summaryOfSpecialization;
  final List<LabeledTicketCount> summaryOfDegree;
  final List<LabeledTicketCount> summaryOfConfirmationVisit;

  bool get isEmpty =>
      summaryOfFloor.isEmpty &&
      summaryOfSpecialization.isEmpty &&
      summaryOfDegree.isEmpty &&
      summaryOfConfirmationVisit.isEmpty;

  factory TechnicalNotesDetails.fromJson(Map<String, dynamic> json) =>
      TechnicalNotesDetails(
        summaryOfFloor: _parseList(
          json['summary_of_floor'],
          FloorNoteSummary.fromJson,
        ),
        summaryOfSpecialization: _parseList(
          json['summary_of_specialization'],
          SpecializationNoteSummary.fromJson,
        ),
        summaryOfDegree: _parseList(
          json['summary_of_degree'],
          LabeledTicketCount.fromJson,
        ),
        summaryOfConfirmationVisit: _parseList(
          json['summary_of_confirmation_visit'],
          LabeledTicketCount.fromJson,
        ),
      );

  static List<T> _parseList<T extends Object>(
    dynamic raw,
    T? Function(dynamic) mapper,
  ) {
    if (raw is! List) return const [];
    return raw.map(mapper).nonNulls.toList();
  }
}

class Inspection {
  Inspection({
    required this.rooms,
    required this.notes,
    this.inspectionArchive,
    this.confirmationArchive,
    this.project,
    this.summary,
    this.technicalDetails,
  });

  final List<Observation>? inspectionArchive, confirmationArchive;
  final List<Room> rooms;
  final List<Observation> notes;
  final InspectionProject? project;
  final TechnicalNotesSummary? summary;
  final TechnicalNotesDetails? technicalDetails;

  late final byRoom = {for (final room in rooms) room.id: room};
  late final bySpaceUid = {
    for (final room in rooms)
      if (room.spaceUid != null && room.spaceUid!.isNotEmpty)
        room.spaceUid!: room,
  };
  late final floors = {for (final room in rooms) room.floorId: room};
  late final bySeverity = {
    for (final severity in Severity.values)
      severity: notes.where((n) => n.severity == severity).length,
  };

  bool get hasNotes => notes.isNotEmpty;
  bool get hasProjectSpaces => rooms.any((r) => r.tourSpace != null);
  bool get hasFloorPlan => hasProjectSpaces
      ? rooms.any((r) => !r.bounds.isEmpty)
      : (notes.isNotEmpty && rooms.any((r) => !r.bounds.isEmpty));
  bool get usesReal360Tour => rooms.any((r) => r.tourSpace?.has360 == true);
  bool get hasTour => hasProjectSpaces
      ? rooms.isNotEmpty
      : (rooms.isNotEmpty && notes.isNotEmpty);

  List<Room> get tourRooms => rooms;

  Room? roomByImageId(int imageId) {
    for (final room in rooms) {
      final images = room.tourSpace?.images;
      if (images == null) continue;
      for (final img in images) {
        if (img.imageId == imageId) return room;
      }
    }
    return null;
  }

  TourSceneImage? sceneImageById(int imageId) {
    for (final room in rooms) {
      final images = room.tourSpace?.images;
      if (images == null) continue;
      for (final img in images) {
        if (img.imageId == imageId) return img;
      }
    }
    return null;
  }

  Room? get defaultTourRoom {
    if (rooms.isEmpty) return null;
    if (hasProjectSpaces) {
      for (final room in rooms) {
        if ((room.tourSpace?.has360 ?? false) &&
            notes.any((n) => n.room == room && n.point360 != null)) {
          return room;
        }
      }
      for (final room in rooms) {
        if (room.tourSpace?.has360 ?? false) return room;
      }
      for (final room in rooms) {
        if (notes.any((n) => n.room == room)) return room;
      }
    }
    return rooms.first;
  }

  int get totalNotesCount =>
      notes.isNotEmpty ? notes.length : (summary?.totalObservations ?? 0);

  int severityCount(Severity severity) {
    if (notes.isNotEmpty) return bySeverity[severity] ?? 0;
    final s = summary;
    if (s == null) return 0;
    return switch (severity) {
      Severity.high => s.high.intValue,
      Severity.mid => s.medium.intValue,
      Severity.low => s.low.intValue,
    };
  }

  int get repairRate => notes.isNotEmpty
      ? (notes.where((n) => n.outcome == Outcome.fixed).length *
                100 /
                notes.length)
            .round()
      : (summary?.rectifiedRatio.intValue ?? 0);
}

int _toInt(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.round();
  if (raw is String) return int.tryParse(raw.trim()) ?? 0;
  return 0;
}

Color? parseHexColor(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final hex = text.startsWith('#') ? text.substring(1) : text;
  if (hex.length != 6 && hex.length != 8) return null;
  final parsed = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  return parsed == null ? null : Color(parsed);
}
