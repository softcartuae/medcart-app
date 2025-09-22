class SplashScreenModel {
  final String screenImage;
  final int isDefault;

  SplashScreenModel({required this.screenImage, required this.isDefault});

  factory SplashScreenModel.fromJson(Map<String, dynamic> json) {
    return SplashScreenModel(
      screenImage: json['screen_image'] ?? '',
      isDefault: json['is_default'] ?? 0,
    );
  }
}

class SplashResponse {
  final bool success;
  final List<SplashScreenModel> data;

  SplashResponse({required this.success, required this.data});

  factory SplashResponse.fromJson(Map<String, dynamic> json) {
    return SplashResponse(
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => SplashScreenModel.fromJson(item))
          .toList() ??
          [],
    );
  }
}