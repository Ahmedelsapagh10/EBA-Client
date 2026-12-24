import 'package:equatable/equatable.dart';

import '../../../project/cubit/project_state.dart';

enum NotificationType {
  visitScheduled,
  inspectionReportReady,
  confirmationScheduled,
  confirmationReportReady,
  tourReady,
  paymentReminder,
  general,
}

class ClientNotification extends Equatable {
  const ClientNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.createdAtLabel,
    this.projectId,
    this.projectName,
    this.targetTab,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? createdAtLabel;
  final bool isRead;
  final String? projectId;
  final String? projectName;
  final ProjectTab? targetTab;

  ClientNotification copyWith({bool? isRead}) => ClientNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    createdAt: createdAt,
    createdAtLabel: createdAtLabel,
    isRead: isRead ?? this.isRead,
    projectId: projectId,
    projectName: projectName,
    targetTab: targetTab,
  );

  factory ClientNotification.fromJson(
    Map<String, dynamic> json, {
    String language = 'ar',
  }) {
    final nested = _asMap(json['data']);
    final id =
        _cleanText(json['id']) ??
        _cleanText(json['notification_id']) ??
        _cleanText(nested?['id']) ??
        '';
    final title =
        _localizedText(json, 'title', language) ??
        _localizedText(nested, 'title', language) ??
        _cleanText(json['subject']) ??
        '';
    final body =
        _localizedText(json, 'body', language) ??
        _localizedText(json, 'message', language) ??
        _localizedText(json, 'description', language) ??
        _localizedText(nested, 'body', language) ??
        _localizedText(nested, 'message', language) ??
        '';
    final rawCreatedAt =
        _cleanText(json['created_at']) ??
        _cleanText(json['date']) ??
        _cleanText(nested?['created_at']);
    final parsedDate = rawCreatedAt == null
        ? null
        : DateTime.tryParse(rawCreatedAt);
    final isRead = json.containsKey('is_read')
        ? _parseBool(json['is_read'])
        : json.containsKey('read')
        ? _parseBool(json['read'])
        : _cleanText(json['read_at']) != null;
    final rawType =
        _cleanText(json['type']) ??
        _cleanText(json['notification_type']) ??
        _cleanText(nested?['type']);
    final type = _parseType(rawType);
    final projectId =
        _cleanText(json['project_uuid']) ??
        _cleanText(nested?['project_uuid']) ??
        _cleanText(json['project_id']) ??
        _cleanText(nested?['project_id']);
    final projectName =
        _localizedText(json, 'project_name', language) ??
        _localizedText(nested, 'project_name', language);

    return ClientNotification(
      id: id,
      type: type,
      title: title.isNotEmpty ? title : body,
      body: body,
      createdAt: parsedDate ?? DateTime.now(),
      createdAtLabel: parsedDate == null ? rawCreatedAt : null,
      isRead: isRead,
      projectId: projectId,
      projectName: projectName,
      targetTab: _resolveTargetTab(type, projectId),
    );
  }

  static NotificationType _parseType(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) return NotificationType.general;
    if (normalized.contains('confirmation') && normalized.contains('report')) {
      return NotificationType.confirmationReportReady;
    }
    if (normalized.contains('confirmation')) {
      return NotificationType.confirmationScheduled;
    }
    if (normalized.contains('report') || normalized.contains('ticket')) {
      return NotificationType.inspectionReportReady;
    }
    if (normalized.contains('tour') || normalized.contains('360')) {
      return NotificationType.tourReady;
    }
    if (normalized.contains('visit') || normalized.contains('schedule')) {
      return NotificationType.visitScheduled;
    }
    if (normalized.contains('payment') || normalized.contains('invoice')) {
      return NotificationType.paymentReminder;
    }
    return NotificationType.general;
  }

  static ProjectTab? _resolveTargetTab(
    NotificationType type,
    String? projectId,
  ) {
    if (projectId == null) return null;
    return switch (type) {
      NotificationType.inspectionReportReady ||
      NotificationType.confirmationReportReady => ProjectTab.notes,
      NotificationType.tourReady => ProjectTab.tour,
      _ => ProjectTab.overview,
    };
  }

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    createdAt,
    createdAtLabel,
    isRead,
    projectId,
    projectName,
    targetTab,
  ];
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _cleanText(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

String? _localizedText(Map<String, dynamic>? map, String key, String language) {
  if (map == null) return null;
  final primary = _cleanText(map['${key}_$language']);
  if (primary != null) return primary;
  final fallbackLang = language == 'ar' ? 'en' : 'ar';
  return _cleanText(map[key]) ?? _cleanText(map['${key}_$fallbackLang']);
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    return normalized == '1' || normalized == 'true';
  }
  return false;
}
