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
    this.projectId,
    this.projectName,
    this.targetTab,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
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
    isRead: isRead ?? this.isRead,
    projectId: projectId,
    projectName: projectName,
    targetTab: targetTab,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    createdAt,
    isRead,
    projectId,
    projectName,
    targetTab,
  ];
}
