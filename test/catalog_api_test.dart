import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eba_client/config/themes/app_theme.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/inspection_request/cubit/request_cubit.dart';
import 'package:eba_client/features/inspection_request/cubit/request_state.dart';
import 'package:eba_client/features/inspection_request/data/model/inspection_order.dart';
import 'package:eba_client/features/inspection_request/data/request_repo.dart';
import 'package:eba_client/features/inspection_request/presentation/screens/payment_webview_screen.dart';
import 'package:eba_client/features/inspection_request/presentation/screens/request_screen.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  final Map<String, dynamic> responses;
  final Map<String, Object> errors;
  final dynamic Function(String path, Map<String, dynamic>? query)? onGet;
  final dynamic Function(String path, Map<String, dynamic>? body)? onPost;
  final List<String> requestedPaths = [];
  final List<(String, Map<String, dynamic>?)> recordedGets = [];
  final List<(String, Map<String, dynamic>?)> recordedPosts = [];

  _FakeApi(this.responses, {this.errors = const {}, this.onGet, this.onPost});

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    requestedPaths.add(path);
    recordedGets.add((path, queryParameters));
    if (errors.containsKey(path)) throw errors[path]!;
    if (onGet != null) {
      final custom = onGet!(path, queryParameters);
      if (custom != null) return custom;
    }
    return responses[path];
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    requestedPaths.add(path);
    recordedPosts.add((path, body));
    if (errors.containsKey(path)) throw errors[path]!;
    if (onPost != null) {
      final custom = onPost!(path, body);
      if (custom != null) return custom;
    }
    return responses[path];
  }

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

class _ToggleableRequestRepo extends RequestRepo {
  _ToggleableRequestRepo(BaseApiConsumer api, this.shouldFail)
    : super(api: api);
  final bool Function() shouldFail;

  @override
  Future<Catalog> catalog() {
    if (shouldFail()) throw const FetchDataException();
    return super.catalog();
  }
}

Map<String, dynamic> _packagesResponse({bool includeApartment = false}) => {
  'data': [
    if (includeApartment)
      {
        'id': 4,
        'name_en': 'Apartment Basic',
        'name_ar': 'شقة أساسية',
        'description_en': 'Quick apartment inspection.',
        'description_ar': 'فحص سريع للشقق.',
        'price': 600,
        'extra_rate': 2,
        'services': [
          {'id': 1, 'key': 'visual', 'price': 500, 'is_additional': false},
        ],
        'package_category': {'id': 2, 'name_en': 'Apartment', 'name_ar': 'شقة'},
      },
    {
      'id': 3,
      'name_en': 'Premium',
      'name_ar': 'الشاملة',
      'description_en':
          'The best choice for full-scale inspection & total peace of mind.',
      'description_ar': 'الخيار الأفضل لفحص شامل واطمئنان تام.',
      'price': 3000,
      'extra_rate': 5,
      'services': [
        {
          'id': 1,
          'name_en': 'Visual Inspection — Architectural & Finishing',
          'name_ar': 'الفحص البصري — الأعمال المعمارية والتشطيبات',
          'price': 500,
          'key': 'visual',
          'icon': '/var/www/ebatest/storage/app/public/services/S1.png',
          'is_additional': false,
        },
        {
          'id': 2,
          'name_en': 'Concrete Quality Assessment',
          'name_ar': 'تقييم جودة الخرسانة',
          'price': 540,
          'key': 'concrete',
          'icon': '/var/www/ebatest/storage/app/public/services/S2.png',
          'is_additional': false,
        },
        {
          'id': 3,
          'name_en': 'Moisture & Waterproofing Inspection',
          'name_ar': 'فحص الرطوبة والعزل المائي',
          'price': 350,
          'key': 'moisture',
          'icon': '/var/www/ebatest/storage/app/public/services/S3.png',
          'is_additional': false,
        },
        {
          'id': 4,
          'name_en': 'Subsurface Inspection (Soil & Foundations)',
          'name_ar': 'فحص ما تحت السطح (التربة والأساسات)',
          'price': 430,
          'key': 'subsurface',
          'icon': '/var/www/ebatest/storage/app/public/services/S4.png',
          'is_additional': false,
        },
        {
          'id': 5,
          'name_en': 'Underground Water Tank Inspection',
          'name_ar': 'فحص خزان المياه الأرضي',
          'price': 455,
          'key': 'waterTank',
          'icon': '/var/www/ebatest/storage/app/public/services/S5.png',
          'is_additional': false,
        },
        {
          'id': 6,
          'name_en': 'Plumbing Inspection',
          'name_ar': 'فحص السباكة',
          'price': 750,
          'key': 'plumbing',
          'icon': '/var/www/ebatest/storage/app/public/services/S6.png',
          'is_additional': false,
        },
        {
          'id': 7,
          'name_en': 'Electrical Inspection',
          'name_ar': 'فحص الكهرباء',
          'price': 750,
          'key': 'electrical',
          'icon': '/var/www/ebatest/storage/app/public/services/S7.png',
          'is_additional': false,
        },
        {
          'id': 8,
          'name_en': 'Mechanical & HVAC Inspection',
          'name_ar': 'فحص الميكانيكا والتكييف',
          'price': 750,
          'key': 'hvac',
          'icon': '/var/www/ebatest/storage/app/public/services/S8.png',
          'is_additional': false,
        },
      ],
      'package_category': {'id': 1, 'name_en': 'Villa', 'name_ar': 'فيلا'},
    },
    {
      'id': 2,
      'name_en': 'Advanced',
      'name_ar': 'المتقدمة',
      'description_en': 'The optimal choice for structural quality assurance.',
      'description_ar': 'الخيار الأمثل لضمان الجودة الإنشائية.',
      'price': 1462,
      'extra_rate': 3.5,
      'services': [
        {'id': 1, 'key': 'visual', 'price': 500, 'is_additional': false},
        {'id': 2, 'key': 'concrete', 'price': 540, 'is_additional': false},
        {'id': 3, 'key': 'moisture', 'price': 350, 'is_additional': false},
        {'id': 4, 'key': 'subsurface', 'price': 430, 'is_additional': false},
        {'id': 5, 'key': 'waterTank', 'price': 455, 'is_additional': false},
        {
          'id': 19,
          'key': 'verificationVisit',
          'price': 550,
          'is_additional': false,
        },
      ],
      'package_category': {'id': 1, 'name_en': 'Villa', 'name_ar': 'فيلا'},
    },
    {
      'id': 1,
      'name_en': 'Basic',
      'name_ar': 'الأساسية',
      'description_en': 'The ideal choice for a quick & reliable check.',
      'description_ar': 'الخيار المثالي للفحص السريع والمطمئن.',
      'price': 810,
      'extra_rate': 2,
      'services': [
        {'id': 1, 'key': 'visual', 'price': 500, 'is_additional': false},
        {'id': 2, 'key': 'concrete', 'price': 540, 'is_additional': false},
        {'id': 3, 'key': 'moisture', 'price': 350, 'is_additional': false},
      ],
      'package_category': {'id': 1, 'name_en': 'Villa', 'name_ar': 'فيلا'},
    },
  ],
  'success': true,
  'code': 200,
};

Map<String, dynamic> _servicesResponse() => {
  'data': [
    {
      'id': 19,
      'name_en': 'Repair Verification Visit',
      'name_ar': 'زيارة فحص فني تأكيدية بعد تنفيذ الإصلاحات',
      'price': 550,
      'key': 'verificationVisit',
      'icon': '/var/www/ebatest/storage/app/public/services/S19.png',
      'is_additional': false,
    },
    {
      'id': 18,
      'name_en': 'Structural Design Review',
      'name_ar': 'مراجعة التصميم الإنشائي',
      'price': 800,
      'key': 'structReview',
      'icon': '/var/www/ebatest/storage/app/public/services/S18.png',
      'is_additional': true,
    },
    {
      'id': 16,
      'name_en': '3D Laser Scanning + As-built',
      'name_ar': 'المسح ثلاثي الأبعاد + مخططات التنفيذ',
      'price': 8330,
      'key': 'asBuilt',
      'icon': '/var/www/ebatest/storage/app/public/services/S16.png',
      'is_additional': true,
    },
    {
      'id': 9,
      'name_en': 'Defects Repair Cost Estimation',
      'name_ar': 'تقدير تكلفة إصلاح العيوب',
      'price': 160,
      'key': 'defectsCost',
      'icon': 'https://ebatest.dla.lat/storage/services/S9.png',
      'is_additional': true,
    },
    {
      'id': 2,
      'name_en': 'Concrete Quality Assessment',
      'name_ar': 'تقييم جودة الخرسانة',
      'price': 540,
      'key': 'concrete',
      'icon': '/var/www/ebatest/storage/app/public/services/S2.png',
      'is_additional': false,
    },
    {
      'id': 1,
      'name_en': 'Visual Inspection — Architectural & Finishing',
      'name_ar': 'الفحص البصري — الأعمال المعمارية والتشطيبات',
      'price': 500,
      'key': 'visual',
      'icon': '/var/www/ebatest/storage/app/public/services/S1.png',
      'is_additional': false,
    },
  ],
  'success': true,
  'code': 200,
};

Map<String, dynamic> _registrationResponse({
  int quotationNo = 133,
  num cost = 5037,
  String link = 'https://pay.example.com/checkout/133',
}) => {
  'data': 'Project registered successfully',
  'quotation': {
    'quotation_no': quotationNo,
    'uuid': 'c6269337-c9a3-4609-942f-46cea1c10e28',
    'project_cost': cost,
    'quotation_cost': cost,
    'quotation_date': '2026-12-23 17:33:08',
    'payment_status': null,
    'payment_link': link,
  },
  'success': true,
  'code': 200,
};

_FakeApi _buildRegistrationApi({
  dynamic Function(String path, Map<String, dynamic>? body)? onPost,
  bool includeApartment = true,
}) => _FakeApi(
  {
    EndPoints.packagesUrl: _packagesResponse(
      includeApartment: includeApartment,
    ),
    EndPoints.servicesUrl: _servicesResponse(),
    EndPoints.countriesUrl: {
      'data': [
        {'id': 2, 'name_ar': 'السعودية', 'name_en': 'Saudi Arabia'},
      ],
      'success': true,
      'code': 200,
    },
  },
  onGet: (path, query) {
    if (path == EndPoints.purposeExaminationsUrl) {
      final page = query?['page'] ?? 1;
      if (page == 1) {
        return {
          'data': [
            {'id': 7, 'name_ar': 'أخرى', 'name_en': 'Other'},
            {'id': 1, 'name_ar': 'شراء عقار', 'name_en': 'Buying a property'},
          ],
          'links': {'next': '${EndPoints.purposeExaminationsUrl}?page=2'},
          'meta': {'current_page': 1, 'last_page': 2, 'total': 3},
          'success': true,
          'code': 200,
        };
      }
      return {
        'data': [
          {
            'id': 2,
            'name_ar': 'استلام عقار',
            'name_en': 'Receiving a property',
          },
        ],
        'links': {'next': null},
        'meta': {'current_page': 2, 'last_page': 2, 'total': 3},
        'success': true,
        'code': 200,
      };
    }
    if (path == EndPoints.regionsUrl) {
      return {
        'data': [
          {'id': 7, 'name_ar': 'الرياض', 'name_en': 'Riyadh'},
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
        'success': true,
        'code': 200,
      };
    }
    if (path == EndPoints.citiesUrl) {
      return {
        'data': [
          {'id': 3295, 'name_ar': 'الرياض', 'name_en': 'Riyadh City'},
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
        'success': true,
        'code': 200,
      };
    }
    if (path == EndPoints.districtsUrl) {
      return {
        'data': [
          {'id': 11, 'name_ar': 'العليا', 'name_en': 'Al Olaya'},
        ],
        'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
        'success': true,
        'code': 200,
      };
    }
    return null;
  },
  onPost: onPost,
);

void _fillValidDetails(RequestCubit cubit, {int? largeArea}) {
  cubit
    ..edit('name', 'اسحاق نيوتن')
    ..edit('phone', '+966 50 000 0000')
    ..edit('email', 'owner@example.com')
    ..selectRegion(
      const LookupItem(id: 7, nameAr: 'الرياض', nameEn: 'Riyadh'),
      'ar',
    )
    ..selectCity(
      const LookupItem(id: 3295, nameAr: 'الرياض', nameEn: 'Riyadh City'),
      'ar',
    )
    ..selectDistrict(
      const LookupItem(id: 11, nameAr: 'العليا', nameEn: 'Al Olaya'),
      'ar',
    )
    ..selectPurpose(
      const LookupItem(id: 1, nameAr: 'شراء عقار', nameEn: 'Buying a property'),
      'ar',
    )
    ..edit('floors', '3');
  if (largeArea != null) {
    cubit
      ..edit('area', 'large')
      ..edit('size', '$largeArea')
      ..edit('confirmed', 'yes');
  } else {
    cubit.edit('area', 'upto400');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Quote.calculateReal', () {
    test('calculates extra-area package, addons, fixed, asBuilt and VAT', () {
      const basic = InspectionPackage(
        '1',
        1400,
        {'visual'},
        id: 1,
        extraRate: 3.5,
      );
      const defectsCost = Service('defectsCost', 250, id: 9, extra: true);
      const verification = Service('verificationVisit', 550, id: 19);
      const asBuilt = Service('asBuilt', 8330, id: 16, extra: true);

      // Exact example from pricing spec: 1400 + 3.5*100 = 1750;
      // defectsCost: floor(250 + (250/400)*100) = 312; subtotal = 2062;
      // VAT = floor(2062 * 0.15) = 309; total = 2371.
      final quote = Quote.calculateReal(
        package: basic,
        services: const [defectsCost],
        area: 500,
      );
      expect(quote.subtotal, 206200);
      expect(quote.tax, 30900);
      expect(quote.total, 237100);

      // verificationVisit stays fixed at 550 regardless of area.
      expect(Quote.serviceAdjustedRiyals(verification, 600), 550);
      // asBuilt uses fixed +17 SAR/m² over 400: 8330 + 17*100 = 10030.
      expect(Quote.serviceAdjustedRiyals(asBuilt, 500), 10030);
    });
  });

  group('Saudi phone normalization & checkout URL detection', () {
    test('normalizes valid Saudi numbers and rejects invalid formats', () {
      expect(RequestCubit.normalizeSaudiPhone('0501234567'), '0501234567');
      expect(RequestCubit.normalizeSaudiPhone('501234567'), '0501234567');
      expect(
        RequestCubit.normalizeSaudiPhone('+966 50-123-4567'),
        '0501234567',
      );
      expect(RequestCubit.normalizeSaudiPhone('00966501234567'), '0501234567');
      expect(RequestCubit.normalizeSaudiPhone('٠٥٠١٢٣٤٥٦٧'), '0501234567');
      expect(RequestCubit.normalizeSaudiPhone('0112345678'), '0112345678');
      expect(RequestCubit.normalizeSaudiPhone('920012345'), '920012345');
      expect(RequestCubit.normalizeSaudiPhone('8001234567'), '8001234567');
      expect(RequestCubit.normalizeSaudiPhone('0401234567'), isNull);
      expect(RequestCubit.normalizeSaudiPhone('12345'), isNull);
    });

    test('detects payment success URLs accurately', () {
      expect(isCheckoutSuccessUrl('https://eba.sa/payment/success'), isTrue);
      expect(isCheckoutSuccessUrl('https://eba.sa/#/success?id=1'), isTrue);
      expect(isCheckoutSuccessUrl('https://eba.sa/checkout/success/'), isTrue);
      expect(isCheckoutSuccessUrl('https://eba.sa/checkout/pay'), isFalse);
      expect(isCheckoutSuccessUrl('https://eba.sa/checkout/failed'), isFalse);
    });
  });

  group('RequestRepo.catalog', () {
    test(
      'sorts packages ascending, derives categories, sorts services, ignores local icon paths',
      () async {
        final api = _FakeApi({
          EndPoints.packagesUrl: _packagesResponse(includeApartment: true),
          EndPoints.servicesUrl: _servicesResponse(),
        });
        final repo = RequestRepo(api: api);

        final catalog = await repo.catalog();

        expect(
          api.requestedPaths,
          containsAll([
            EndPoints.packagesUrl,
            EndPoints.packageCategoriesUrl,
            EndPoints.servicesUrl,
            EndPoints.purposeExaminationsUrl,
            EndPoints.regionsUrl,
          ]),
        );
        expect(catalog.packages, hasLength(4));
        expect(catalog.packages.map((p) => p.id), [1, 2, 3, 4]);
        expect(catalog.categories.map((c) => c.id), [1, 2]);
        expect(catalog.packages[2].id, 3);
        expect(catalog.packages[2].key, '3');
        expect(catalog.packages[2].riyals, 3000);
        expect(catalog.packages[2].extraRate, 5.0);
        expect(catalog.packages[2].localizedName('ar'), 'الشاملة');
        expect(catalog.packages[2].localizedName('en'), 'Premium');
        expect(catalog.packages[2].localizedCategory('ar'), 'فيلا');
        expect(catalog.packages[2].included, hasLength(8));

        expect(catalog.packages[1].extraRate, 3.5);
        expect(catalog.packages[1].included, contains('verificationVisit'));

        // Merged & sorted ascending by id.
        expect(catalog.services.first.id, 1);
        expect(catalog.services.last.id, 19);
        expect(catalog.services.where((s) => s.extra).map((s) => s.key), [
          'defectsCost',
          'asBuilt',
          'structReview',
        ]);
        expect(
          catalog.services.firstWhere((s) => s.key == 'visual').icon,
          isNull,
        );
        expect(
          catalog.services.firstWhere((s) => s.key == 'defectsCost').icon,
          'https://ebatest.dla.lat/storage/services/S9.png',
        );
      },
    );

    test(
      'keeps packages when services endpoint fails and throws only if both fail',
      () async {
        final partial = RequestRepo(
          api: _FakeApi(
            {EndPoints.packagesUrl: _packagesResponse()},
            errors: {EndPoints.servicesUrl: const NotFoundException()},
          ),
        );
        final catalog = await partial.catalog();
        expect(catalog.packages, hasLength(3));
        expect(catalog.services.length, greaterThanOrEqualTo(8));

        expect(() => RequestRepo().catalog(), throwsA(isA<ServerException>()));
        expect(
          () => RequestRepo(
            api: _FakeApi({
              EndPoints.packagesUrl: {'success': false, 'message': 'Error'},
              EndPoints.servicesUrl: {'success': true, 'data': 'bad'},
            }),
          ).catalog(),
          throwsA(isA<FetchDataException>()),
        );
      },
    );

    test(
      'handles pagination, instant category filtering, and cascading locations',
      () async {
        final api = _buildRegistrationApi();
        final repo = RequestRepo(api: api);
        final cubit = RequestCubit(
          repo,
          const Portfolio(
            name: 'eba EndUser',
            phone: '0550000000',
            projects: [],
          ),
        );
        addTearDown(cubit.close);

        await cubit.load();
        expect(cubit.state.catalog?.categories, hasLength(2));
        expect(cubit.state.selectedCategoryId, 1);
        expect(cubit.state.visiblePackages, hasLength(3));
        expect(cubit.state.catalog?.purposesHasMore, isTrue);

        // Fetch page 2 of purpose-examinations.
        final page2 = await cubit.fetchPurposeExaminations(page: 2);
        expect(page2.currentPage, 2);
        expect(page2.hasMore, isFalse);
        expect(page2.items.single.id, 2);

        // Switching category filters client-side with zero extra network calls
        // when packages for that category are already loaded.
        final getsBefore = api.recordedGets.length;
        await cubit.selectCategory(2);
        expect(cubit.state.selectedCategoryId, 2);
        expect(cubit.state.visiblePackages.single.id, 4);
        expect(api.recordedGets.length, getsBefore);

        // Cascading region -> city -> district selection and parent reset.
        final regions = await cubit.fetchRegions();
        cubit.selectRegion(regions.items.single, 'ar');
        final cities = await cubit.fetchCities();
        expect(api.recordedGets.last.$2?['region_id'], 7);
        cubit.selectCity(cities.items.single, 'ar');
        final districts = await cubit.fetchDistricts();
        expect(api.recordedGets.last.$2?['city_id'], 3295);
        cubit.selectDistrict(districts.items.single, 'ar');
        expect(cubit.state.selectedDistrictId, 11);

        // Changing region clears city and district.
        cubit.selectRegion(
          const LookupItem(id: 9, nameAr: 'القصيم', nameEn: 'Qassim'),
          'ar',
        );
        expect(cubit.state.selectedCityId, isNull);
        expect(cubit.state.selectedDistrictId, isNull);

        // Selecting Other purpose activates isOtherPurpose.
        cubit.selectPurpose(
          const LookupItem(id: 7, nameAr: 'أخرى', nameEn: 'Other'),
          'ar',
        );
        expect(cubit.state.isOtherPurpose, isTrue);

        // Countries lookup parses cleanly.
        final countries = await repo.getCountries();
        expect(countries.items.single.id, 2);
      },
    );

    test(
      'loads categories from package-category/list and fetches missing category packages on demand',
      () async {
        final api = _FakeApi(
          {
            EndPoints.packageCategoriesUrl: {
              'data': [
                {'id': 2, 'name_en': 'Apartment', 'name_ar': 'شقة'},
                {'id': 1, 'name_en': 'Villa', 'name_ar': 'فيلا'},
              ],
              'success': true,
              'code': 200,
            },
            EndPoints.servicesUrl: _servicesResponse(),
          },
          onGet: (path, query) {
            if (path == EndPoints.packagesUrl) {
              if (query?['package_category_id'] == 2) {
                return {
                  'data': [
                    {
                      'id': 4,
                      'name_en': 'Apartment Basic',
                      'name_ar': 'شقة أساسية',
                      'price': 600,
                      'extra_rate': 2,
                      'services': [
                        {'id': 1, 'key': 'visual', 'price': 500},
                      ],
                      'package_category': {
                        'id': 2,
                        'name_en': 'Apartment',
                        'name_ar': 'شقة',
                      },
                    },
                  ],
                  'success': true,
                  'code': 200,
                };
              }
              return _packagesResponse(includeApartment: false);
            }
            return null;
          },
        );
        final cubit = RequestCubit(
          RequestRepo(api: api),
          const Portfolio(name: 'Test', phone: '0550000000', projects: []),
        );
        addTearDown(cubit.close);

        await cubit.load();
        expect(cubit.state.catalog?.categories.map((c) => c.id), [1, 2]);
        expect(cubit.state.selectedCategoryId, 1);
        expect(cubit.state.visiblePackages, hasLength(3));

        await cubit.selectCategory(2);
        expect(cubit.state.selectedCategoryId, 2);
        expect(cubit.state.visiblePackages.single.id, 4);
        expect(
          api.recordedGets.any(
            (call) =>
                call.$1 == EndPoints.packagesUrl &&
                call.$2?['package_category_id'] == 2,
          ),
          isTrue,
        );
      },
    );
  });

  group('Registration & WebView payment cycle', () {
    test(
      'custom visual dependency auto-adds and locks visual until dependents removed',
      () async {
        final api = _buildRegistrationApi();
        final cubit = RequestCubit(
          RequestRepo(api: api),
          const Portfolio(name: 'Test', phone: '0550000000', projects: []),
        );
        addTearDown(cubit.close);
        await cubit.load();

        cubit.edit('package', 'custom');
        cubit.toggle('defectsCost');
        expect(cubit.state.custom, containsAll(['defectsCost', 'visual']));
        expect(cubit.state.visualLocked, isTrue);

        // Cannot uncheck visual while defectsCost is selected.
        cubit.toggle('visual');
        expect(cubit.state.custom, contains('visual'));

        // Removing defectsCost unlocks visual.
        cubit.toggle('defectsCost');
        expect(cubit.state.visualLocked, isFalse);
        cubit.toggle('visual');
        expect(cubit.state.custom, isEmpty);
      },
    );

    test(
      'ready package runs addons step, posts package_id + addon IDs, caches quotation, completes web payment',
      () async {
        var postCount = 0;
        final api = _buildRegistrationApi(
          onPost: (path, body) {
            postCount++;
            return _registrationResponse(quotationNo: 130 + postCount);
          },
        );
        final cubit = RequestCubit(
          RequestRepo(api: api),
          const Portfolio(name: 'Test', phone: '0550000000', projects: []),
        );
        addTearDown(cubit.close);
        await cubit.load();

        cubit.edit('package', '1');
        expect(cubit.state.hasAddonsStep, isTrue);
        await cubit.next('ar', packageLabel: 'الأساسية', purposeLabel: '');
        expect(cubit.state.step, RequestStep.details);

        _fillValidDetails(cubit, largeArea: 500);
        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.addons);

        // Select one additional service (defectsCost id 9).
        cubit.toggle('defectsCost');
        expect(cubit.state.addons, {'defectsCost'});
        expect(cubit.state.quote.total, cubit.state.quote.subtotal);

        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.payment);
        expect(postCount, 1);
        expect(cubit.state.quotation?.quotationNo, 131);
        expect(cubit.state.payableTotalHalalas, 503700);
        expect(api.recordedPosts.single.$1, EndPoints.submitOrder.url);
        expect(api.recordedPosts.single.$2, {
          'package_id': '1',
          'service_ids': [9],
          'owner_name': 'اسحاق نيوتن',
          'owner_phone': '0500000000',
          'owner_email': 'owner@example.com',
          'district_id': 11,
          'purpose_examination_id': 1,
          'other_purpose_examination': null,
          'number_of_floors': 3,
          'area': 500,
        });

        // Going back and next without changing data reuses cached quotation.
        cubit.back();
        expect(cubit.state.step, RequestStep.addons);
        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.payment);
        expect(postCount, 1);

        // Changing addons invalidates cache and posts a new registration.
        cubit.back();
        cubit.toggle('structReview');
        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(postCount, 2);
        expect(cubit.state.quotation?.quotationNo, 132);
        expect(api.recordedPosts.last.$2?['service_ids'], [9, 18]);

        // Closing checkout early keeps quotation & shows payment_incomplete.
        cubit.markWebPaymentIncomplete();
        expect(cubit.state.step, RequestStep.payment);
        expect(cubit.state.errors['form'], 'payment_incomplete');
        expect(cubit.state.quotation?.quotationNo, 132);

        // Completing checkout transitions to receipt.
        cubit.completeWebPayment();
        expect(cubit.state.step, RequestStep.receipt);
        expect(cubit.state.result?.status, PaymentStatus.paid);
        expect(cubit.state.result?.reference, '#132');
      },
    );

    test(
      'custom package skips addons step and posts package_id: null with all service_ids',
      () async {
        final api = _buildRegistrationApi(
          onPost: (path, body) => _registrationResponse(),
        );
        final cubit = RequestCubit(
          RequestRepo(api: api),
          const Portfolio(name: 'Test', phone: '0550000000', projects: []),
        );
        addTearDown(cubit.close);
        await cubit.load();

        cubit.edit('package', 'custom');
        cubit.toggle('structReview'); // auto-adds visual (id 1) + 18
        expect(cubit.state.hasAddonsStep, isFalse);

        await cubit.next('ar', packageLabel: 'صمّم باقتك', purposeLabel: '');
        expect(cubit.state.step, RequestStep.details);

        _fillValidDetails(cubit);
        await cubit.next(
          'ar',
          packageLabel: 'صمّم باقتك',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.payment);
        expect(api.recordedPosts.single.$2?['package_id'], isNull);
        expect(api.recordedPosts.single.$2?['service_ids'], [1, 18]);
        expect(api.recordedPosts.single.$2?['area'], 400);
      },
    );

    test(
      'maps 422 ValidationException errors back to form fields and returns to details',
      () async {
        final api = _buildRegistrationApi(
          onPost: (path, body) =>
              throw const ValidationException('The given data was invalid.', {
                'owner_phone': 'رقم الجوال غير صالح',
                'district_id': 'الحي غير صحيح',
              }),
        );
        final cubit = RequestCubit(
          RequestRepo(api: api),
          const Portfolio(name: 'Test', phone: '0550000000', projects: []),
        );
        addTearDown(cubit.close);
        await cubit.load();

        cubit.edit('package', '1');
        await cubit.next('ar', packageLabel: 'الأساسية', purposeLabel: '');
        _fillValidDetails(cubit);
        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.addons);

        await cubit.next(
          'ar',
          packageLabel: 'الأساسية',
          purposeLabel: 'شراء عقار',
        );
        expect(cubit.state.step, RequestStep.details);
        expect(cubit.state.errors['phone'], 'رقم الجوال غير صالح');
        expect(cubit.state.errors['district_id'], 'الحي غير صحيح');
      },
    );
  });

  testWidgets(
    'RequestScreen shows structured empty layout and retries cleanly',
    (tester) async {
      rootBundle.evict('assets/lang/ar.json');
      var shouldFail = true;
      final api = _FakeApi({
        EndPoints.packagesUrl: _packagesResponse(),
        EndPoints.servicesUrl: _servicesResponse(),
      });
      final repo = _ToggleableRequestRepo(api, () => shouldFail);
      await tester.pumpWidget(
        EasyLocalization(
          key: const ValueKey('retry-test'),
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
              home: BlocProvider(
                create: (_) => RequestCubit(
                  repo,
                  const Portfolio(
                    name: 'eba EndUser',
                    phone: '0550000000',
                    projects: [],
                  ),
                )..load(),
                child: const RequestScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('اختر الباقة التي تناسب احتياجاتك'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      expect(find.text('الشاملة'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('3,000'), findsOneWidget);
    },
  );

  testWidgets(
    'RequestScreen displays live packages and custom services in AR/EN',
    (tester) async {
      Future<void> pumpLocale(Locale locale) async {
        rootBundle.evict('assets/lang/${locale.languageCode}.json');
        final api = _FakeApi({
          EndPoints.packagesUrl: _packagesResponse(),
          EndPoints.servicesUrl: _servicesResponse(),
        });
        await tester.pumpWidget(
          EasyLocalization(
            key: ValueKey(locale),
            supportedLocales: const [Locale('ar'), Locale('en')],
            path: 'assets/lang',
            startLocale: locale,
            saveLocale: false,
            child: Builder(
              builder: (context) => MaterialApp(
                theme: AppTheme.lightTheme,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: BlocProvider(
                  create: (_) => RequestCubit(
                    RequestRepo(api: api),
                    const Portfolio(
                      name: 'eba EndUser',
                      phone: '0550000000',
                      projects: [],
                    ),
                  )..load(),
                  child: const RequestScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pumpLocale(const Locale('ar'));
      expect(find.text('الشاملة'), findsOneWidget);
      expect(find.text('المتقدمة'), findsOneWidget);
      expect(find.text('الأساسية'), findsOneWidget);
      expect(find.text('فيلا'), findsWidgets);
      expect(find.text('3,000'), findsOneWidget);

      // Selecting Premium reveals its included core services in Arabic.
      await tester.ensureVisible(find.text('الشاملة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الشاملة'));
      await tester.pumpAndSettle();
      expect(
        find.text('الفحص البصري — الأعمال المعمارية والتشطيبات'),
        findsOneWidget,
      );

      // Selecting Custom Package reveals core and additional services.
      await tester.ensureVisible(find.text('صمّم باقتك الخاصة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('صمّم باقتك الخاصة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('مراجعة التصميم الإنشائي'));
      await tester.pumpAndSettle();
      expect(find.text('مراجعة التصميم الإنشائي'), findsOneWidget);
      // Tapping structReview (800) auto-selects & locks visual (500) -> 1,300.
      await tester.tap(find.text('مراجعة التصميم الإنشائي'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1,300'), findsWidgets);

      // English rendering.
      await pumpLocale(const Locale('en'));
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
      expect(find.text('Basic'), findsOneWidget);
      expect(find.text('Villa'), findsWidgets);
    },
  );
}
