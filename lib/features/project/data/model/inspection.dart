import 'dart:ui';

import '../../../main_screen/data/model/inspection_project.dart';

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
  });
  final String id, name, building, floor, floorId, kind;
  final String? panorama;
  final Rect bounds;
  final List<String> doors;
  String get path => '$building › $floor › $name';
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
  });
  final String code, title, description, recommendation;
  final String? photo;
  final Room room;
  final Specialty specialty;
  final Severity severity;
  final Outcome outcome;
  // Both offsets are normalized. Position is relative to the room, viewpoint to the full panorama.
  final Offset position, viewpoint;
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

  factory TechnicalNotesSummary.fromJson(Map<String, dynamic> json) {
    final totalRaw = json['total_observations'];
    final total = totalRaw is num
        ? totalRaw.toInt()
        : int.tryParse(totalRaw?.toString().trim() ?? '') ?? 0;
    return TechnicalNotesSummary(
      totalObservations: total,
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

class NoteSummaryItem {
  const NoteSummaryItem({
    required this.label,
    required this.count,
    this.colorHex,
  });

  final String label;
  final int count;
  final String? colorHex;

  Color? get color => parseHexColor(colorHex);

  static NoteSummaryItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label =
        (raw['name'] ??
                raw['title'] ??
                raw['label'] ??
                raw['floor_name'] ??
                raw['specialization_name'] ??
                raw['degree_name'] ??
                raw['status_label'] ??
                raw['status'])
            ?.toString()
            .trim();
    if (label == null || label.isEmpty) return null;
    final rawCount = raw['count'] ?? raw['total'] ?? raw['tickets_count'] ?? 0;
    final count = rawCount is num
        ? rawCount.toInt()
        : int.tryParse(rawCount.toString().trim()) ?? 0;
    final color = (raw['degree_color'] ?? raw['color'])?.toString().trim();
    return NoteSummaryItem(label: label, count: count, colorHex: color);
  }
}

class TechnicalNotesDetails {
  const TechnicalNotesDetails({
    this.summaryOfFloor = const [],
    this.summaryOfSpecialization = const [],
    this.summaryOfDegree = const [],
    this.summaryOfConfirmationVisit = const [],
  });

  final List<NoteSummaryItem> summaryOfFloor;
  final List<NoteSummaryItem> summaryOfSpecialization;
  final List<NoteSummaryItem> summaryOfDegree;
  final List<NoteSummaryItem> summaryOfConfirmationVisit;

  bool get isEmpty =>
      summaryOfFloor.isEmpty &&
      summaryOfSpecialization.isEmpty &&
      summaryOfDegree.isEmpty &&
      summaryOfConfirmationVisit.isEmpty;

  factory TechnicalNotesDetails.fromJson(Map<String, dynamic> json) =>
      TechnicalNotesDetails(
        summaryOfFloor: _parseSummaryList(json['summary_of_floor']),
        summaryOfSpecialization: _parseSummaryList(
          json['summary_of_specialization'],
        ),
        summaryOfDegree: _parseSummaryList(json['summary_of_degree']),
        summaryOfConfirmationVisit: _parseSummaryList(
          json['summary_of_confirmation_visit'],
        ),
      );

  static List<NoteSummaryItem> _parseSummaryList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map(NoteSummaryItem.fromJson).nonNulls.toList();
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
  late final floors = {for (final room in rooms) room.floorId: room};
  late final bySeverity = {
    for (final severity in Severity.values)
      severity: notes.where((n) => n.severity == severity).length,
  };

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

Color? parseHexColor(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final hex = text.startsWith('#') ? text.substring(1) : text;
  if (hex.length != 6 && hex.length != 8) return null;
  final parsed = int.tryParse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  return parsed == null ? null : Color(parsed);
}
