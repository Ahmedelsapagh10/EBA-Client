import 'dart:ui';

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

class Inspection {
  Inspection({
    required this.rooms,
    required this.notes,
    this.inspectionArchive,
    this.confirmationArchive,
  });
  final List<Observation>? inspectionArchive, confirmationArchive;
  final List<Room> rooms;
  final List<Observation> notes;
  late final byRoom = {for (final room in rooms) room.id: room};
  late final floors = {for (final room in rooms) room.floorId: room};
  late final bySeverity = {
    for (final severity in Severity.values)
      severity: notes.where((n) => n.severity == severity).length,
  };
  int get repairRate => notes.isEmpty
      ? 0
      : (notes.where((n) => n.outcome == Outcome.fixed).length *
                100 /
                notes.length)
            .round();
}
