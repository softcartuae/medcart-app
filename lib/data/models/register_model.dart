class UserModel {
  final int id;
  final int shopId;
  final String name;
  final String mobileNo;
  final String email;
  final String? address;
  final String? distance;
  final int? isDelivery;
  final String? emailVerifiedAt;
  final bool? isSuperAdmin;
  final bool? isShopAdmin;
  final bool? isStaff;
  final String? image;
  final double? latitude;
  final double? longitude;
  final String language;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? accessToken;
  final String? tokenType;

  UserModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.mobileNo,
    required this.email,
    this.address,
    this.distance,
    this.isDelivery,
    this.emailVerifiedAt,
    this.isSuperAdmin,
    this.isShopAdmin,
    this.isStaff,
    this.image,
    this.latitude,
    this.longitude,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    this.accessToken,
    this.tokenType,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int? ?? 0,
      shopId: int.tryParse(json['shop_id']?.toString() ?? '0') ?? 0,
      name: json['name'] as String? ?? '',
      mobileNo: json['mobile_no'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String?,
      distance: json['distance']?.toString(),
      isDelivery: json['is_delivery'] as int?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      isSuperAdmin: json['is_super_admin'] as bool? ?? false,
      isShopAdmin: json['is_shop_admin'] as bool? ?? false,
      isStaff: json['is_staff'] as bool? ?? false,
      image: json['image'] as String?,
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      language: json['language'] as String? ?? 'English',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime(2000, 1, 1)
          : DateTime(2000, 1, 1),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at']) ?? DateTime(2000, 1, 1)
          : DateTime(2000, 1, 1),
      accessToken: json['access_token'] as String?,
      tokenType: json['token_type'] as String?,
    );
  }
}

class RegisterResponse {
  final bool success;
  final String message;
  final UserModel? user;

  RegisterResponse({
    required this.success,
    required this.message,
    this.user,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? 'Unknown error',
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}