import 'package:equatable/equatable.dart';

class AuthDevice extends Equatable {
  const AuthDevice({this.id, this.name});

  final int? id;
  final String? name;

  factory AuthDevice.fromJson(Map<String, dynamic> json) =>
      AuthDevice(id: _parseInt(json['id']), name: json['name']?.toString());

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

class LoginModel extends Equatable {
  const LoginModel({
    this.token,
    this.id,
    this.name,
    this.image,
    this.nationalId,
    this.notificationsEnabled = false,
    this.darkMode = false,
    this.language,
    this.mobile,
    this.device,
    this.message,
    this.success = false,
    this.code,
  });

  final String? token;
  final int? id;
  final String? name;
  final String? image;
  final String? nationalId;
  final bool notificationsEnabled;
  final bool darkMode;
  final String? language;
  final String? mobile;
  final AuthDevice? device;
  final String? message;
  final bool success;
  final int? code;

  bool get isAuthenticated => token != null && token!.trim().isNotEmpty;

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    final rawDevice = json['device'];
    return LoginModel(
      token: json['token']?.toString(),
      id: _parseInt(json['id']),
      name: json['name']?.toString(),
      image: json['image']?.toString(),
      nationalId: json['national_id']?.toString(),
      notificationsEnabled: _parseBool(json['notification']),
      darkMode: _parseBool(json['dark_mode']),
      language: json['language']?.toString(),
      mobile: json['mobile']?.toString(),
      device: rawDevice is Map<String, dynamic>
          ? AuthDevice.fromJson(rawDevice)
          : rawDevice is Map
          ? AuthDevice.fromJson(Map<String, dynamic>.from(rawDevice))
          : null,
      message: json['message']?.toString(),
      success: _parseBool(json['success']),
      code: _parseInt(json['code']),
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'id': id,
    'name': name,
    'image': image,
    'national_id': nationalId,
    'notification': notificationsEnabled ? 1 : 0,
    'dark_mode': darkMode ? 1 : 0,
    'language': language,
    'mobile': mobile,
    'device': device?.toJson(),
    'message': message,
    'success': success,
    'code': code,
  };

  @override
  String toString() =>
      'LoginModel{id: $id, name: $name, mobile: $mobile, device: $device, '
      'success: $success, code: $code}';

  @override
  List<Object?> get props => [
    token,
    id,
    name,
    image,
    nationalId,
    notificationsEnabled,
    darkMode,
    language,
    mobile,
    device,
    message,
    success,
    code,
  ];
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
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
