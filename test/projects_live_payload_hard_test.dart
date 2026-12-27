import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/data/model/login_model.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/main_screen/screens/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PayloadApi implements BaseApiConsumer {
  _PayloadApi(this.payload);
  final Map<String, dynamic> payload;
  final List<Map<String, dynamic>?> queries = [];

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    queries.add(queryParameters);
    return payload;
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

  @override
  Future<dynamic> put(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

  @override
  Future<dynamic> delete(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();
}

class _SessionLogin extends LoginRepo {
  @override
  LoginModel? get session => const LoginModel(
    token: 'test-token',
    name: 'eba EndUser',
    mobile: '0550000000',
  );
}

const _liveProjectsJson = r'''
{
  "data": {
    "stats": {
      "projects_count": 20,
      "total_reports_approved_count": 5,
      "total_tickets_count": 15,
      "total_visits_count": 8
    },
    "projects": [
      {
        "id": 2,
        "uuid": "2f11e139-2f98-4666-b4bc-7c1c94b41336",
        "building_image": null,
        "project_name": "PArk",
        "package_name": "الشاملة",
        "address": "العبله , الرياض - مبنى من طابق واحد يحتوي 2 مساحة",
        "district_name": "العبله",
        "tickets_count": 6,
        "report_project_revision": {
          "revision": "V0",
          "technical_manager_approved_date": null
        },
        "confirmation_project_revision": {
          "revision": "V00",
          "technical_manager_approved_date": null
        },
        "current_project_step": {
          "key": "confirmation_visit",
          "title": "الزيارة التأكيدية",
          "order": 4,
          "status": "in_progress",
          "status_label": "قيد التنفيذ"
        },
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "completed", "status_label": "مكتمل"},
          {"key": "confirmation_visit", "title": "الزيارة التأكيدية", "order": 4, "status": "in_progress", "status_label": "قيد التنفيذ"},
          {"key": "confirmation_report", "title": "تقرير الزيارة التأكيدية", "order": 5, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 6, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 29,
        "uuid": "4b2809a7-7b83-4fcf-bcc6-a33d943b0674",
        "building_image": "https://rdapps.blr1.digitaloceanspaces.com/uploads/inspection/1796726900457836_camera.webp",
        "project_name": "test project",
        "package_name": "الأساسية",
        "address": "غزايل , مكة المكرمة - فيلا سكنية - مبنى من طابق واحد يحتوي 2 مساحة",
        "district_name": "غزايل",
        "tickets_count": 0,
        "report_project_revision": {
          "revision": "V0",
          "technical_manager_approved_date": null
        },
        "confirmation_project_revision": {
          "revision": "V00",
          "technical_manager_approved_date": null
        },
        "current_project_step": {
          "key": "closed",
          "title": "إغلاق",
          "order": 6,
          "status": "completed",
          "status_label": "مكتمل"
        },
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "completed", "status_label": "مكتمل"},
          {"key": "confirmation_visit", "title": "الزيارة التأكيدية", "order": 4, "status": "completed", "status_label": "مكتمل"},
          {"key": "confirmation_report", "title": "تقرير الزيارة التأكيدية", "order": 5, "status": "completed", "status_label": "مكتمل"},
          {"key": "closed", "title": "إغلاق", "order": 6, "status": "completed", "status_label": "مكتمل"}
        ]
      },
      {
        "id": 83,
        "uuid": "cad8a88d-5b44-4e3c-baaf-9cbc73c2f83e",
        "building_image": "https://rdapps.blr1.digitaloceanspaces.com/uploads/inspection/1798020247462393.webp",
        "project_name": "project for test.  yehiaa 23\\12",
        "package_name": "المتقدمة",
        "address": "العبله , الرياض - فيلا سكنية - 3 مبانٍ من 6 طوابق تحتوي 14 مساحة",
        "district_name": "العبله",
        "tickets_count": 8,
        "report_project_revision": {
          "revision": "V0",
          "technical_manager_approved_date": null
        },
        "confirmation_project_revision": null,
        "current_project_step": {
          "key": "inspection_report",
          "title": "تقرير الفحص",
          "order": 3,
          "status": "in_progress",
          "status_label": "قيد التنفيذ"
        },
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "in_progress", "status_label": "قيد التنفيذ"},
          {"key": "confirmation_visit", "title": "الزيارة التأكيدية", "order": 4, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "confirmation_report", "title": "تقرير الزيارة التأكيدية", "order": 5, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 6, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 100,
        "uuid": "e3ab9ebe-3b12-4f26-9204-1550ac617464",
        "building_image": null,
        "project_name": null,
        "package_name": null,
        "address": "الشفاء , الجوف",
        "district_name": "الشفاء",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "confirmation_visit", "title": "الزيارة التأكيدية", "order": 4, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "confirmation_report", "title": "تقرير الزيارة التأكيدية", "order": 5, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 6, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 103,
        "uuid": "de16f6ff-b0de-449c-a13f-d036ad4672cb",
        "building_image": null,
        "project_name": null,
        "package_name": "الأساسية",
        "address": "الشفاء , الجوف",
        "district_name": "الشفاء",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 105,
        "uuid": "06b797d2-ec3c-4e4a-a822-381bcf0af799",
        "building_image": null,
        "project_name": null,
        "package_name": "المتقدمة",
        "address": "البوادي , الجوف",
        "district_name": "البوادي",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 106,
        "uuid": "92e91d45-bdea-46b6-b3f9-bcb8153587fc",
        "building_image": null,
        "project_name": null,
        "package_name": null,
        "address": "البوادي , الجوف",
        "district_name": "البوادي",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 107,
        "uuid": "51be163f-9878-4a7d-9b01-914efe1f4c12",
        "building_image": null,
        "project_name": null,
        "package_name": null,
        "address": "حي المعارض , الحدود الشماليه",
        "district_name": "حي المعارض",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 108,
        "uuid": "64837f45-f121-4a43-bd01-96e3fd1e8984",
        "building_image": null,
        "project_name": null,
        "package_name": "الأساسية",
        "address": "الحماد , الجوف",
        "district_name": "الحماد",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 109,
        "uuid": "81f7f39b-d5db-4ce7-af7f-c5fca3d0dbe2",
        "building_image": null,
        "project_name": null,
        "package_name": "الأساسية",
        "address": "طفيله , القصيم",
        "district_name": "طفيله",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 110,
        "uuid": "de9bdcfc-c2f6-44c6-8fcd-86eec8f822a7",
        "building_image": null,
        "project_name": null,
        "package_name": "الأساسية",
        "address": "ابو خسيفه , الرياض",
        "district_name": "ابو خسيفه",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 111,
        "uuid": "362c2790-c0f6-4036-9a82-53525721a7a9",
        "building_image": null,
        "project_name": "wwwww",
        "package_name": "الشاملة",
        "address": "العبله , الرياض",
        "district_name": "العبله",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 112,
        "uuid": "4e2d482c-d010-4b73-ac53-61f20852dd90",
        "building_image": null,
        "project_name": "ووووووو",
        "package_name": "الأساسية",
        "address": "العبله , الرياض",
        "district_name": "العبله",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 113,
        "uuid": "0a2629ac-772d-4d5e-9d03-7cc845fa14ad",
        "building_image": null,
        "project_name": "test",
        "package_name": "الأساسية",
        "address": "الصغو , الرياض",
        "district_name": "الصغو",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 114,
        "uuid": "bdb0e61d-f7d3-4648-9f2a-b377603e5725",
        "building_image": null,
        "project_name": "test",
        "package_name": "الشاملة",
        "address": "السدره , المدينة المنورة",
        "district_name": "السدره",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 115,
        "uuid": "69ac193c-ef18-4793-a5f8-c411f1c9be0c",
        "building_image": null,
        "project_name": "www",
        "package_name": "المتقدمة",
        "address": "ملحات , مكة المكرمة",
        "district_name": "ملحات",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "confirmation_visit", "title": "الزيارة التأكيدية", "order": 4, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "confirmation_report", "title": "تقرير الزيارة التأكيدية", "order": 5, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 6, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 116,
        "uuid": "14ae0a8e-7afb-41f4-862a-b72389dc9b1f",
        "building_image": null,
        "project_name": "trtwe",
        "package_name": "الشاملة",
        "address": "غزايل , مكة المكرمة",
        "district_name": "غزايل",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 117,
        "uuid": "01c5c3ee-42b4-4cd2-9e5c-f2f9ab4f92e7",
        "building_image": null,
        "project_name": "uuu",
        "package_name": "الأساسية",
        "address": "العبله , الرياض",
        "district_name": "العبله",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "in_progress", "status_label": "قيد التنفيذ"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 121,
        "uuid": "01a63a92-7b14-4e1e-999d-a51c9b6fdbf8",
        "building_image": null,
        "project_name": "njjj",
        "package_name": "الشاملة",
        "address": "الملك عبدالله , الرياض",
        "district_name": "الملك عبدالله",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      },
      {
        "id": 122,
        "uuid": "7536d916-8cb5-4589-8079-41ac3b73d163",
        "building_image": null,
        "project_name": null,
        "package_name": "المتقدمة",
        "address": "حي الصناعية , الحدود الشماليه",
        "district_name": "حي الصناعية",
        "tickets_count": 0,
        "report_project_revision": {"revision": "V0", "technical_manager_approved_date": null},
        "confirmation_project_revision": null,
        "current_project_step": {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
        "project_steps": [
          {"key": "inspection_request", "title": "طلب الفحص", "order": 1, "status": "completed", "status_label": "مكتمل"},
          {"key": "inspection_visit", "title": "زيارة الفحص", "order": 2, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "inspection_report", "title": "تقرير الفحص", "order": 3, "status": "pending", "status_label": "قيد الانتظار"},
          {"key": "closed", "title": "إغلاق", "order": 4, "status": "pending", "status_label": "قيد الانتظار"}
        ]
      }
    ]
  },
  "success": true,
  "code": 200
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('20-project live payload hard test', () {
    test('schema has zero unknown or missing keys across all 20 projects', () {
      final decoded = jsonDecode(_liveProjectsJson) as Map<String, dynamic>;
      expect(decoded.keys.toSet(), {'data', 'success', 'code'});

      final data = decoded['data'] as Map<String, dynamic>;
      expect(data.keys.toSet(), {'stats', 'projects'});

      final stats = data['stats'] as Map<String, dynamic>;
      expect(stats.keys.toSet(), {
        'projects_count',
        'total_reports_approved_count',
        'total_tickets_count',
        'total_visits_count',
      });

      final projects = (data['projects'] as List).cast<Map<String, dynamic>>();
      expect(projects, hasLength(20));

      const expectedProjectKeys = {
        'id',
        'uuid',
        'building_image',
        'project_name',
        'package_name',
        'address',
        'district_name',
        'tickets_count',
        'report_project_revision',
        'confirmation_project_revision',
        'current_project_step',
        'project_steps',
      };
      const expectedStepKeys = {
        'key',
        'title',
        'order',
        'status',
        'status_label',
      };
      const expectedRevisionKeys = {
        'revision',
        'technical_manager_approved_date',
      };

      for (final project in projects) {
        expect(project.keys.toSet(), expectedProjectKeys);
        final currentStep =
            project['current_project_step'] as Map<String, dynamic>;
        expect(currentStep.keys.toSet(), expectedStepKeys);
        expect(
          ProjectStageKey.tryParse(currentStep['key'] as String?),
          isNotNull,
        );
        expect(
          ProjectStepStatus.tryParse(currentStep['status'] as String?),
          isNotNull,
        );

        for (final step
            in (project['project_steps'] as List)
                .cast<Map<String, dynamic>>()) {
          expect(step.keys.toSet(), expectedStepKeys);
          expect(ProjectStageKey.tryParse(step['key'] as String?), isNotNull);
          expect(
            ProjectStepStatus.tryParse(step['status'] as String?),
            isNotNull,
          );
        }

        final reportRev =
            project['report_project_revision'] as Map<String, dynamic>?;
        if (reportRev != null) {
          expect(reportRev.keys.toSet(), expectedRevisionKeys);
        }
        final confirmRev =
            project['confirmation_project_revision'] as Map<String, dynamic>?;
        if (confirmRev != null) {
          expect(confirmRev.keys.toSet(), expectedRevisionKeys);
        }
      }
    });

    test(
      'parses all 20 projects, stats, special characters, and 6x3 filters accurately',
      () async {
        final decoded = jsonDecode(_liveProjectsJson) as Map<String, dynamic>;
        final api = _PayloadApi(decoded);
        final repo = MainRepo(api: api, login: _SessionLogin());

        final arPortfolio = await repo.getProjects('ar');
        final enPortfolio = await repo.getProjects('en');

        expect(arPortfolio.projects, hasLength(20));
        expect(arPortfolio.projectCount, 20);
        expect(arPortfolio.reportCount, 5);
        expect(arPortfolio.observationCount, 15);
        expect(arPortfolio.visitsCount, 8);

        // Unique IDs & UUIDs across all 20 projects.
        expect(arPortfolio.projects.map((p) => p.id).toSet(), hasLength(20));
        expect(
          arPortfolio.projects.map((p) => p.apiUuid).toSet(),
          hasLength(20),
        );

        // Project #29: closed & completed, all 6 steps completed.
        final p29 = arPortfolio.projects.firstWhere((p) => p.id == '#29');
        expect(p29.currentStageKey, ProjectStageKey.closed);
        expect(p29.currentStepStatus, ProjectStepStatus.completed);
        expect(p29.steps, hasLength(6));
        expect(p29.steps.every((s) => s.isCompleted), isTrue);
        expect(
          p29.image,
          startsWith('https://rdapps.blr1.digitaloceanspaces.com/'),
        );

        // Project #83: backslash name, 8 tickets, inspection_report in_progress.
        final p83 = arPortfolio.projects.firstWhere((p) => p.id == '#83');
        expect(p83.name, r'project for test.  yehiaa 23\12');
        expect(p83.observationCount, 8);
        expect(p83.currentStageKey, ProjectStageKey.inspectionReport);
        expect(p83.currentStepStatus, ProjectStepStatus.inProgress);

        // Project #100: nullable name/package with 6 dynamic steps.
        final p100Ar = arPortfolio.projects.firstWhere((p) => p.id == '#100');
        final p100En = enPortfolio.projects.firstWhere((p) => p.id == '#100');
        expect(p100Ar.name, 'مشروع #100');
        expect(p100En.name, 'Project #100');
        expect(p100Ar.package, isEmpty);
        expect(p100Ar.steps, hasLength(6));

        // Stress-test every stage and status filter combination in MainCubit.
        final cubit = MainCubit(repo, _SessionLogin());
        addTearDown(cubit.close);
        await cubit.load('ar');
        expect(cubit.state.visible, hasLength(20));

        cubit.selectStage(ProjectStageKey.inspectionVisit);
        expect(cubit.state.visible, hasLength(17));

        cubit.selectStepStatus(ProjectStepStatus.inProgress);
        expect(cubit.state.visible.map((p) => p.id), ['#100', '#115', '#117']);

        cubit.selectStepStatus(ProjectStepStatus.pending);
        expect(cubit.state.visible, hasLength(14));

        cubit.selectStage(null);
        expect(cubit.state.visible, hasLength(14));

        cubit.selectStepStatus(ProjectStepStatus.inProgress);
        expect(cubit.state.visible.map((p) => p.id), [
          '#2',
          '#83',
          '#100',
          '#115',
          '#117',
        ]);

        cubit.selectStepStatus(ProjectStepStatus.completed);
        expect(cubit.state.visible.map((p) => p.id), ['#29']);

        cubit.selectStage(ProjectStageKey.closed);
        expect(cubit.state.visible.map((p) => p.id), ['#29']);

        cubit.selectStepStatus(ProjectStepStatus.pending);
        expect(cubit.state.visible, isEmpty);
      },
    );

    testWidgets(
      'MainScreen renders, filters, and scrolls all 20 live projects cleanly',
      (tester) async {
        rootBundle.evict('assets/lang/ar.json');
        final decoded = jsonDecode(_liveProjectsJson) as Map<String, dynamic>;
        final api = _PayloadApi(decoded);
        final repo = MainRepo(api: api, login: _SessionLogin());
        final cubit = MainCubit(repo, _SessionLogin());
        addTearDown(cubit.close);

        await tester.pumpWidget(
          EasyLocalization(
            key: const ValueKey('live-20-projects-screen'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            path: 'assets/lang',
            startLocale: const Locale('ar'),
            saveLocale: false,
            child: Builder(
              builder: (context) => MaterialApp(
                theme: AppTheme.lightTheme,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: BlocProvider.value(
                  value: cubit,
                  child: const MainScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Header stats match backend values (20, 5, 15, 8).
        expect(find.text('20'), findsWidgets);
        expect(find.text('5'), findsWidgets);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('8'), findsOneWidget);

        // Tap "مكتمل" -> only #29 (test project) appears.
        await tester.tap(find.text('مكتمل'));
        await tester.pumpAndSettle();
        expect(find.text('#29'), findsOneWidget);
        expect(find.text('test project'), findsOneWidget);
        expect(find.text('إغلاق · مكتمل'), findsOneWidget);

        // Tap "قيد التنفيذ" -> 5 projects including #2 (PArk) and #83.
        await tester.tap(find.text('قيد التنفيذ'));
        await tester.pumpAndSettle();
        expect(find.text('#2'), findsOneWidget);
        expect(find.text('PArk'), findsOneWidget);

        // Clear status filter and scroll through the 20-item list without errors.
        await tester.tap(find.text('قيد التنفيذ'));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -1800),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
