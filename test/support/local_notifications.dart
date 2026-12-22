import 'package:eba_client/features/notifications/data/model/client_notification.dart';
import 'package:eba_client/features/notifications/data/notifications_repo.dart';
import 'package:eba_client/features/project/cubit/project_state.dart';

class LocalNotifications extends NotificationsRepo {
  final Map<String, bool> _readOverrides = {};

  static const _ids = [
    'n-confirm-report',
    'n-insp-report',
    'n-visit-sched',
    'n-tour-ready',
    'n-confirm-sched',
    'n-new-request',
  ];

  @override
  Future<List<ClientNotification>> getNotifications(String language) async {
    final ar = language == 'ar';
    final defaults = <ClientNotification>[
      ClientNotification(
        id: 'n-confirm-report',
        type: NotificationType.confirmationReportReady,
        title: ar
            ? 'اعتماد تقرير الزيارة التأكيدية'
            : 'Confirmation report approved',
        body: ar
            ? 'فيلا الياسمين · تم اعتماد تقرير التأكيد. يمكنك مراجعة حالة الإصلاحات.'
            : 'Al Yasmin Villa · The follow-up report is ready. Review the repair status.',
        createdAt: DateTime(2026, 11, 20, 14, 30),
        isRead: false,
        projectId: 'P-1042',
        projectName: ar ? 'فيلا الياسمين' : 'Al Yasmin Villa',
        targetTab: ProjectTab.notes,
      ),
      ClientNotification(
        id: 'n-insp-report',
        type: NotificationType.inspectionReportReady,
        title: ar ? 'تقرير الفحص متاح الآن' : 'Inspection report ready',
        body: ar
            ? 'دوبلكس الملقا · تقرير الفحص متاح الآن، ويتضمن 19 ملاحظة.'
            : 'Al Malqa Duplex · Your inspection report is ready with 19 findings.',
        createdAt: DateTime(2026, 11, 18, 11, 15),
        isRead: false,
        projectId: 'P-1088',
        projectName: ar ? 'دوبلكس الملقا' : 'Al Malqa Duplex',
        targetTab: ProjectTab.notes,
      ),
      ClientNotification(
        id: 'n-visit-sched',
        type: NotificationType.visitScheduled,
        title: ar ? 'تم جدولة زيارة الفحص' : 'Inspection visit scheduled',
        body: ar
            ? 'فيلا حطين · تم تحديد موعد زيارة الفحص في 24 نوفمبر 2026.'
            : 'Hittin Villa · Your inspection is scheduled for 24 November 2026.',
        createdAt: DateTime(2026, 11, 16, 9, 45),
        isRead: false,
        projectId: 'P-1101',
        projectName: ar ? 'فيلا حطين' : 'Hittin Villa',
        targetTab: ProjectTab.overview,
      ),
      ClientNotification(
        id: 'n-tour-ready',
        type: NotificationType.tourReady,
        title: ar ? 'الجولة الافتراضية 360° جاهزة' : '360° virtual tour ready',
        body: ar
            ? 'فيلا الياسمين · يمكنك استكشاف الغرف والملاحظات عبر الجولة التفاعلية والمخطط.'
            : 'Al Yasmin Villa · Explore rooms and findings in the interactive tour and floor plan.',
        createdAt: DateTime(2026, 11, 14, 16, 0),
        isRead: false,
        projectId: 'P-1042',
        projectName: ar ? 'فيلا الياسمين' : 'Al Yasmin Villa',
        targetTab: ProjectTab.tour,
      ),
      ClientNotification(
        id: 'n-confirm-sched',
        type: NotificationType.confirmationScheduled,
        title: ar ? 'موعد الزيارة التأكيدية' : 'Confirmation visit scheduled',
        body: ar
            ? 'عمارة النرجس السكنية · تم تحديد موعد زيارة التأكيد.'
            : 'Al Narjis Residential Building · The follow-up visit has been scheduled.',
        createdAt: DateTime(2026, 11, 10, 12, 20),
        isRead: true,
        projectId: 'P-1057',
        projectName: ar
            ? 'عمارة النرجس السكنية'
            : 'Al Narjis Residential Building',
        targetTab: ProjectTab.overview,
      ),
      ClientNotification(
        id: 'n-new-request',
        type: NotificationType.paymentReminder,
        title: ar ? 'اطلب فحص عقار جديد' : 'Request a new inspection',
        body: ar
            ? 'اختر الباقة المناسبة واحجز موعد فحص عقارك القادم بسهولة.'
            : 'Choose a package and book your next property inspection easily.',
        createdAt: DateTime(2026, 11, 5, 10, 0),
        isRead: true,
      ),
    ];

    return [
      for (final item in defaults)
        item.copyWith(isRead: _readOverrides[item.id] ?? item.isRead),
    ];
  }

  @override
  Future<void> setReadStatus(
    String notificationId, {
    required bool isRead,
  }) async {
    _readOverrides[notificationId] = isRead;
  }

  @override
  Future<void> markAllAsRead() async {
    for (final id in _ids) {
      _readOverrides[id] = true;
    }
  }

  @override
  void reset() {
    _readOverrides.clear();
  }
}
