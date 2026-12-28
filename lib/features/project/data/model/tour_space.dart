import 'dart:ui';

import 'inspection.dart';

class TourViewAngle {
  const TourViewAngle({required this.yaw, required this.pitch, this.fov = 90});

  final double yaw;
  final double pitch;
  final double fov;

  factory TourViewAngle.fromJson(dynamic raw) {
    if (raw is! Map) {
      return const TourViewAngle(yaw: 0, pitch: 0);
    }
    return TourViewAngle(
      yaw: _toDouble(raw['yaw']),
      pitch: _toDouble(raw['pitch']),
      fov: _toDouble(raw['fov'], fallback: 90),
    );
  }
}

class TourConnection {
  const TourConnection({
    required this.connectionId,
    required this.type,
    required this.sourceSpaceUid,
    required this.sourceImageId,
    required this.targetSpaceUid,
    required this.targetImageId,
    required this.targetLabel,
    required this.hotspot,
    required this.targetView,
  });

  final int connectionId;
  final String type;
  final String sourceSpaceUid;
  final int sourceImageId;
  final String targetSpaceUid;
  final int targetImageId;
  final String targetLabel;
  final TourViewAngle hotspot;
  final TourViewAngle targetView;

  bool get isSpaceEntrance => type == 'space_entrance';
  bool get isImageConnection => type == 'image_connection';

  static TourConnection? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final targetImageId = _toInt(raw['target_image_id']);
    final sourceImageId = _toInt(raw['source_image_id']);
    final targetSpaceUid = (raw['target_space_uid'] ?? '').toString().trim();
    final sourceSpaceUid = (raw['source_space_uid'] ?? '').toString().trim();
    if (targetImageId == 0 && targetSpaceUid.isEmpty) return null;
    return TourConnection(
      connectionId: _toInt(raw['connection_id']),
      type: (raw['type'] ?? 'space_entrance').toString().trim(),
      sourceSpaceUid: sourceSpaceUid,
      sourceImageId: sourceImageId,
      targetSpaceUid: targetSpaceUid,
      targetImageId: targetImageId,
      targetLabel: (raw['target_label'] ?? '').toString().trim(),
      hotspot: TourViewAngle.fromJson(raw['hotspot']),
      targetView: TourViewAngle.fromJson(raw['target_view']),
    );
  }
}

class TourSceneImage {
  const TourSceneImage({
    required this.imageId,
    required this.imageUrl,
    required this.imageName,
    required this.imageOrder,
    required this.isDefault,
    required this.defaultView,
    this.entrances = const [],
    this.reachedFrom = const [],
  });

  final int imageId;
  final String imageUrl;
  final String imageName;
  final int imageOrder;
  final bool isDefault;
  final TourViewAngle defaultView;
  final List<TourConnection> entrances;
  final List<TourConnection> reachedFrom;

  static TourSceneImage? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final imageId = _toInt(raw['image_id']);
    final imageUrl = (raw['image_url'] ?? '').toString().trim();
    if (imageId == 0 || imageUrl.isEmpty) return null;
    return TourSceneImage(
      imageId: imageId,
      imageUrl: imageUrl,
      imageName: (raw['image_name'] ?? '').toString().trim(),
      imageOrder: _toInt(raw['image_order']),
      isDefault: raw['is_default'] == true,
      defaultView: TourViewAngle.fromJson(raw['default_view']),
      entrances: _parseConnections(raw['entrances']),
      reachedFrom: _parseConnections(raw['reached_from']),
    );
  }

  static List<TourConnection> _parseConnections(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map(TourConnection.fromJson).nonNulls.toList();
  }
}

class TicketPoint360 {
  const TicketPoint360({
    required this.yaw,
    required this.pitch,
    required this.fov,
    required this.imageId,
    required this.imageUrl,
    required this.imageName,
    required this.imageOrder,
    required this.spaceUid,
  });

  final double yaw;
  final double pitch;
  final double fov;
  final int imageId;
  final String imageUrl;
  final String imageName;
  final int imageOrder;
  final String spaceUid;

  static TicketPoint360? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final imageId = _toInt(raw['image_id']);
    final spaceUid = (raw['space_uid'] ?? '').toString().trim();
    if (imageId == 0 && spaceUid.isEmpty) return null;
    return TicketPoint360(
      yaw: _toDouble(raw['yaw']),
      pitch: _toDouble(raw['pitch']),
      fov: _toDouble(raw['fov'], fallback: 90),
      imageId: imageId,
      imageUrl: (raw['image_url'] ?? '').toString().trim(),
      imageName: (raw['image_name'] ?? '').toString().trim(),
      imageOrder: _toInt(raw['image_order']),
      spaceUid: spaceUid,
    );
  }
}

class SpaceTicketData {
  const SpaceTicketData({
    required this.id,
    required this.code,
    required this.description,
    required this.order,
    required this.specialty,
    required this.specialtyName,
    required this.severity,
    required this.outcome,
    this.specialtyId,
    this.severityLabel,
    this.severityColorHex,
    this.outcomeLabel,
    this.reportId,
    this.createdAt,
    this.point360,
  });

  final int id;
  final String code;
  final String description;
  final int order;
  final int? reportId;
  final int? specialtyId;
  final Specialty specialty;
  final String specialtyName;
  final Severity severity;
  final String? severityLabel;
  final String? severityColorHex;
  final Outcome outcome;
  final String? outcomeLabel;
  final String? createdAt;
  final TicketPoint360? point360;

  static SpaceTicketData? fromJson(dynamic raw, {required String language}) {
    if (raw is! Map) return null;
    final id = _toInt(raw['id']);
    final order = _toInt(raw['order']);
    final rawCode = raw['ticket_code']?.toString().trim();
    final code = (rawCode != null && rawCode.isNotEmpty)
        ? rawCode
        : (id > 0 ? '#$id' : 'N-${order.toString().padLeft(3, '0')}');
    final description = (raw['description'] ?? '').toString().trim();

    final specMap = raw['specialization'] is Map
        ? raw['specialization'] as Map
        : null;
    final specialtyId = specMap != null ? _toInt(specMap['id']) : null;
    final specialtyName = _pickLocalized(
      specMap,
      language: language,
      enKey: 'name_en',
      arKey: 'name_ar',
      fallbackKey: 'name',
    );
    final specialty = _mapSpecialty(
      nameEn: specMap?['name_en']?.toString() ?? '',
      nameAr: specMap?['name_ar']?.toString() ?? '',
      groupId: specMap != null ? _toInt(specMap['group_id']) : 0,
    );

    final degreeMap = raw['degree'] is Map ? raw['degree'] as Map : null;
    final reportDegreeMap = raw['report_degree'] is Map
        ? raw['report_degree'] as Map
        : _historyDegree(raw['report_last_history']);
    final confirmDegreeMap = raw['confirmation_degree'] is Map
        ? raw['confirmation_degree'] as Map
        : _historyDegree(raw['confirmation_last_history']);

    final severitySource =
        reportDegreeMap ??
        (degreeMap != null && degreeMap['ticket_type']?.toString() == 'report'
            ? degreeMap
            : null);
    final severity = _mapSeverity(severitySource);
    final severityLabel = severitySource != null
        ? _pickLocalized(
            severitySource,
            language: language,
            enKey: 'name',
            arKey: 'name_ar',
            fallbackKey: 'name',
          )
        : null;
    final severityColorHex = severitySource?['color']?.toString().trim();

    final outcomeSource =
        confirmDegreeMap ??
        (degreeMap != null &&
                degreeMap['ticket_type']?.toString() == 'confirmation'
            ? degreeMap
            : null);
    final outcome = _mapOutcome(outcomeSource);
    final outcomeLabel = outcomeSource != null
        ? _pickLocalized(
            outcomeSource,
            language: language,
            enKey: 'name',
            arKey: 'name_ar',
            fallbackKey: 'name',
          )
        : null;

    return SpaceTicketData(
      id: id,
      code: code,
      description: description,
      order: order,
      reportId: raw['report_id'] != null ? _toInt(raw['report_id']) : null,
      specialtyId: specialtyId == 0 ? null : specialtyId,
      specialty: specialty,
      specialtyName: specialtyName,
      severity: severity,
      severityLabel: severityLabel?.isNotEmpty == true ? severityLabel : null,
      severityColorHex: severityColorHex?.isNotEmpty == true
          ? severityColorHex
          : null,
      outcome: outcome,
      outcomeLabel: outcomeLabel?.isNotEmpty == true ? outcomeLabel : null,
      createdAt: raw['created_at']?.toString().trim(),
      point360: TicketPoint360.fromJson(raw['point_360']),
    );
  }

  static Map? _historyDegree(dynamic history) {
    if (history is! Map) return null;
    final degree = history['ticket_degree'];
    return degree is Map ? degree : null;
  }
}

class TourSpace {
  const TourSpace({
    required this.id,
    required this.projectId,
    required this.spaceName,
    required this.floorName,
    required this.buildingName,
    this.spaceArea,
    this.ceilingHeight,
    this.spaceUid,
    this.images = const [],
    this.tickets = const [],
  });

  final int id;
  final int projectId;
  final String spaceName;
  final String floorName;
  final String buildingName;
  final String? spaceArea;
  final String? ceilingHeight;
  final String? spaceUid;
  final List<TourSceneImage> images;
  final List<SpaceTicketData> tickets;

  bool get has360 => images.isNotEmpty;
  String get floorId => '$buildingName::$floorName';

  TourSceneImage? get defaultImage {
    if (images.isEmpty) return null;
    for (final img in images) {
      if (img.isDefault) return img;
    }
    return images.first;
  }

  TourSceneImage? imageById(int? imageId) {
    if (imageId == null) return defaultImage;
    for (final img in images) {
      if (img.imageId == imageId) return img;
    }
    return defaultImage;
  }

  static TourSpace? fromJson(dynamic raw, {required String language}) {
    if (raw is! Map) return null;
    final id = _toInt(raw['id']);
    final spaceName = (raw['space_name'] ?? '').toString().trim();
    if (id == 0 && spaceName.isEmpty) return null;
    final floorName = (raw['floor_name'] ?? '').toString().trim();
    final buildingName = (raw['building_name'] ?? '').toString().trim();

    final data360 = raw['data_360'] is Map ? raw['data_360'] as Map : null;
    final spaceUid = data360?['space_uid']?.toString().trim();
    final rawImages = data360?['images'];
    final images = rawImages is List
        ? (rawImages.map(TourSceneImage.fromJson).nonNulls.toList()
            ..sort((a, b) => a.imageOrder.compareTo(b.imageOrder)))
        : const <TourSceneImage>[];

    final rawTickets = raw['tickets'];
    final tickets = rawTickets is List
        ? rawTickets
              .map((t) => SpaceTicketData.fromJson(t, language: language))
              .nonNulls
              .toList()
        : const <SpaceTicketData>[];

    final areaText = raw['space_area']?.toString().trim();
    final ceilingText = raw['ceiling_height']?.toString().trim();

    return TourSpace(
      id: id,
      projectId: _toInt(raw['project_id']),
      spaceName: spaceName.isNotEmpty ? spaceName : '#$id',
      floorName: floorName,
      buildingName: buildingName,
      spaceArea: areaText?.isNotEmpty == true ? areaText : null,
      ceilingHeight: ceilingText?.isNotEmpty == true ? ceilingText : null,
      spaceUid: spaceUid?.isNotEmpty == true ? spaceUid : null,
      images: images,
      tickets: tickets,
    );
  }
}

class InspectionSpacesBundle {
  const InspectionSpacesBundle({required this.rooms, required this.notes});

  final List<Room> rooms;
  final List<Observation> notes;

  factory InspectionSpacesBundle.fromSpaces(
    List<TourSpace> spaces, {
    List<TourSpace>? ticketSpaces,
  }) {
    final ticketsBySpaceId = ticketSpaces == null
        ? null
        : {for (final space in ticketSpaces) space.id: space.tickets};
    final spaceIds = spaces.map((space) => space.id).toSet();
    final uidToRoomId = <String, String>{};
    for (final space in spaces) {
      if (space.spaceUid != null && space.spaceUid!.isNotEmpty) {
        uidToRoomId[space.spaceUid!] = '${space.id}';
      }
    }

    final rooms = <Room>[];
    final notes = <Observation>[];

    for (final space in [
      ...spaces,
      if (ticketSpaces != null)
        for (final space in ticketSpaces)
          if (!spaceIds.contains(space.id)) space,
    ]) {
      final doorRoomIds = <String>{};
      for (final img in space.images) {
        for (final conn in img.entrances) {
          if (conn.isSpaceEntrance && conn.targetSpaceUid != space.spaceUid) {
            final targetId = uidToRoomId[conn.targetSpaceUid];
            if (targetId != null) doorRoomIds.add(targetId);
          }
        }
        for (final conn in img.reachedFrom) {
          if (conn.isSpaceEntrance && conn.sourceSpaceUid != space.spaceUid) {
            final sourceId = uidToRoomId[conn.sourceSpaceUid];
            if (sourceId != null) doorRoomIds.add(sourceId);
          }
        }
      }

      final room = Room(
        id: '${space.id}',
        name: space.spaceName,
        building: space.buildingName,
        floor: space.floorName,
        floorId: space.floorId,
        bounds: Rect.zero,
        doors: doorRoomIds.toList(),
        kind: _inferRoomKind(space.spaceName),
        panorama: space.defaultImage?.imageUrl,
        tourSpace: space,
        spaceUid: space.spaceUid,
        area: space.spaceArea,
        ceilingHeight: space.ceilingHeight,
      );
      rooms.add(room);

      final tickets = ticketsBySpaceId == null
          ? space.tickets
          : ticketsBySpaceId[space.id] ?? const [];
      for (final ticket in tickets) {
        final p = ticket.point360;
        final viewpoint = p != null
            ? Offset(
                ((p.yaw + 180) % 360) / 360,
                ((90 - p.pitch) / 180).clamp(0.0, 1.0),
              )
            : const Offset(0.5, 0.5);
        notes.add(
          Observation(
            code: ticket.code,
            ticketId: ticket.id > 0 ? ticket.id : null,
            room: room,
            specialty: ticket.specialty,
            severity: ticket.severity,
            outcome: ticket.outcome,
            title: ticket.description.isNotEmpty
                ? ticket.description
                : ticket.code,
            description: ticket.description,
            recommendation: '',
            position: const Offset(0.5, 0.5),
            viewpoint: viewpoint,
            point360: p,
            specialtyId: ticket.specialtyId,
            specialtyLabel: ticket.specialtyName.isNotEmpty
                ? ticket.specialtyName
                : null,
            severityLabel: ticket.severityLabel,
            severityColorHex: ticket.severityColorHex,
            outcomeLabel: ticket.outcomeLabel,
            createdAt: ticket.createdAt,
          ),
        );
      }
    }

    notes.sort((a, b) => a.code.compareTo(b.code));
    return InspectionSpacesBundle(rooms: rooms, notes: notes);
  }
}

int _toInt(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.round();
  if (raw is String) return int.tryParse(raw.trim()) ?? 0;
  return 0;
}

double _toDouble(dynamic raw, {double fallback = 0}) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw.trim()) ?? fallback;
  return fallback;
}

String _pickLocalized(
  Map? map, {
  required String language,
  required String enKey,
  required String arKey,
  required String fallbackKey,
}) {
  if (map == null) return '';
  final primary = language == 'ar' ? map[arKey] : map[enKey];
  final secondary = language == 'ar' ? map[enKey] : map[arKey];
  for (final candidate in [primary, map[fallbackKey], secondary]) {
    final text = candidate?.toString().trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return '';
}

Specialty _mapSpecialty({
  required String nameEn,
  required String nameAr,
  required int groupId,
}) {
  final text = '${nameEn.toLowerCase()} $nameAr';
  if (text.contains('fire') || text.contains('حريق')) return Specialty.fire;
  if (text.contains('moist') ||
      text.contains('waterproof') ||
      text.contains('رطوبة') ||
      text.contains('عزل')) {
    return Specialty.moist;
  }
  if (text.contains('plumb') || text.contains('سباكة')) return Specialty.plumb;
  if (text.contains('elec') || text.contains('كهرباء')) return Specialty.elec;
  if (text.contains('mech') ||
      text.contains('hvac') ||
      text.contains('ميكانيك') ||
      text.contains('تكييف')) {
    return Specialty.mech;
  }
  if (text.contains('struct') ||
      text.contains('construct') ||
      text.contains('إنشائ') ||
      groupId == 2) {
    return Specialty.str;
  }
  return Specialty.arch;
}

Severity _mapSeverity(Map? degree) {
  if (degree == null) return Severity.mid;
  final name = '${degree['name'] ?? ''} ${degree['name_ar'] ?? ''}'
      .toLowerCase();
  if (name.contains('high') ||
      name.contains('critical') ||
      name.contains('مرتفع') ||
      name.contains('عالي')) {
    return Severity.high;
  }
  if (name.contains('minor') ||
      name.contains('low') ||
      name.contains('طفيف') ||
      name.contains('منخفض')) {
    return Severity.low;
  }
  return Severity.mid;
}

Outcome _mapOutcome(Map? degree) {
  if (degree == null) return Outcome.open;
  final name = '${degree['name'] ?? ''} ${degree['name_ar'] ?? ''}'
      .toLowerCase();
  if (name.contains('not rectified') ||
      name.contains('لم تُعالَج') ||
      name.contains('لم تعالج')) {
    return Outcome.notfixed;
  }
  if (name.contains('partial') || name.contains('جزئية')) {
    return Outcome.none;
  }
  if (name.contains('rectified') || name.contains('تمت المعالجة')) {
    return Outcome.fixed;
  }
  if (name.contains('new') || name.contains('جديد')) {
    return Outcome.fresh;
  }
  return Outcome.open;
}

String _inferRoomKind(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('bath') ||
      lower.contains('toilet') ||
      lower.contains('حمام')) {
    return 'wet';
  }
  if (lower.contains('kitchen') || lower.contains('مطبخ')) return 'kitchen';
  if (lower.contains('bed') || lower.contains('نوم')) return 'bed';
  return 'living';
}
