import 'dart:convert';
import 'dart:ui';

import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/inspection_request/data/model/inspection_order.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';

import 'client_data.g.dart';

typedef _Json = Map<String, dynamic>;

final _Json _data = jsonDecode(clientJson) as _Json;
final _projects = (_data['projects'] as List).cast<_Json>();
final _findings = (_data['findings'] as List).cast<_Json>();

String get clientPhone => _data['client']['phone'] as String;
String clientName(String language) =>
    _data['client']['name'][language] as String;

List<String> notifications(String language) => [
  for (final item in _data['notifications']) item[language] as String,
];

Catalog localCatalog() {
  final catalog = _data['catalog'] as _Json;
  return Catalog(
    [
      for (final p in catalog['packages'])
        InspectionPackage(
          p['key'],
          p['riyals'],
          Set<String>.from(p['included']),
        ),
    ],
    [
      for (final s in catalog['services'])
        Service(s['key'], s['riyals'], extra: s['extra'] ?? false),
    ],
    List<String>.from(catalog['cities']),
    catalog['taxPercent'],
  );
}

ReportVersion? _report(_Json? version) => version == null
    ? null
    : ReportVersion(
        version['version'],
        DateTime.parse(version['date']),
        version['pages'],
      );

List<InspectionProject> properties(String language) => [
  for (final p in _projects)
    InspectionProject(
      id: p['id'],
      name: p['name'][language],
      location: p['location'][language],
      propertyType: p['propertyType'][language],
      package: p['package'][language],
      image: p['image'],
      status: InspectionStatus.values.byName(p['status']),
      inspectionDate: DateTime.tryParse(p['inspectionDate'] ?? ''),
      inspectionReport: _report(p['inspectionReport']),
      confirmationReport: _report(p['confirmationReport']),
      observationCount: (p['notes'] as List).length,
      inspector: p['inspector']?[language],
      confirmationInspector: p['confirmationInspector']?[language],
      area: p['area']?[language],
      land: p['land']?[language],
      age: p['age']?[language],
      deed: p['deed'],
      address: p['address']?[language],
      coordinates: p['coordinates'],
    ),
];

Inspection inspectionFor(String projectId, String language) {
  final project = _projects.singleWhere(
    (p) => p['id'] == projectId,
    orElse: () => throw const NotFoundException(),
  );
  final rooms = <String, Room>{};
  for (final r in project['rooms']) {
    final bounds = (r['bounds'] as List).cast<num>();
    // Floor plans use a 120 x 80 grid. Door IDs are local to this project.
    final room = Room(
      id: r['id'],
      name: r['name'][language],
      building: r['building'][language],
      floor: r['floor'][language],
      floorId: r['floorId'],
      kind: r['kind'],
      bounds: Rect.fromLTWH(
        bounds[0] / 120,
        bounds[1] / 80,
        bounds[2] / 120,
        bounds[3] / 80,
      ),
      doors: List<String>.from(r['doors']),
    );
    rooms[room.id] = room;
  }

  final notes = <String, Observation>{};
  for (final n in project['notes']) {
    final finding = _findings[n['finding']];
    final point = (n['position'] as List).cast<num>();
    final view = (n['viewpoint'] as List).cast<num>();
    final note = Observation(
      code: n['code'],
      ticketId: notes.length + 1,
      room: rooms[n['room']]!,
      specialty: Specialty.values.byName(n['specialty']),
      severity: Severity.values.byName(n['severity']),
      outcome: Outcome.values.byName(n['outcome']),
      title: finding['title'][language],
      description: finding['description'][language],
      recommendation: finding['recommendation'][language],
      position: Offset(point[0].toDouble(), point[1].toDouble()),
      viewpoint: Offset(view[0] / 100, view[1] / 100),
    );
    notes[note.code] = note;
  }

  List<Observation>? archive(_Json? report) => report == null
      ? null
      : List.unmodifiable([for (final code in report['codes']) notes[code]!]);

  return Inspection(
    rooms: List.unmodifiable(rooms.values),
    notes: List.unmodifiable(notes.values),
    inspectionArchive: archive(project['inspectionReport']),
    confirmationArchive: archive(project['confirmationReport']),
  );
}
