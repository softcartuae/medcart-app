class PromotionSingle {
  final bool success;
  final List<PromotionData> data;

  PromotionSingle({
    required this.success,
    required this.data,
  });

  factory PromotionSingle.fromJson(Map<String, dynamic> json) {
    return PromotionSingle(
      success: json['success'] ?? false,
      data: (json['data'] as List<dynamic>?)
          ?.map((item) => PromotionData.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class PromotionData {
  final int id;
  final String promotionId;
  final int shopId;
  final String name;
  final String? description;
  final String type;
  final bool? isMain;
  final int status;
  final String start;
  final String end;
  final String banner;
  final List<PromotionItem> items;

  PromotionData({
    required this.id,
    required this.promotionId,
    required this.shopId,
    required this.name,
    this.description,
    required this.type,
    this.isMain,
    required this.status,
    required this.start,
    required this.end,
    required this.banner,
    required this.items,
  });

  factory PromotionData.fromJson(Map<String, dynamic> json) {
    return PromotionData(
      id: json['id'] ?? 0,
      promotionId: json['promotion_id'] ?? '',
      shopId: json['shop_id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      description: json['description'],
      type: json['type'] ?? 'Unknown',
      isMain: json['is_main'] != null ? json['is_main'] == 1 : null,
      status: json['status'] ?? 0,
      start: json['start'] ?? '',
      end: json['end'] ?? '',
      banner: json['banner'] ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => PromotionItem.fromJson(item))
          .toList() ??
          [],
    );
  }
}

class PromotionItem {
  final int id;
  final int productId;
  final String discountType;
  final String discountValue;
  final int quantityLimit;
  final String promotionPrice;
  final Product product;

  PromotionItem({
    required this.id,
    required this.productId,
    required this.discountType,
    required this.discountValue,
    required this.quantityLimit,
    required this.promotionPrice,
    required this.product,
  });

  factory PromotionItem.fromJson(Map<String, dynamic> json) {
    return PromotionItem(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      discountType: json['discount_type'] ?? 'Unknown',
      discountValue: json['discount_value'] ?? '0.00',
      quantityLimit: json['quantity_limit'] ?? 0,
      promotionPrice: json['promotion_price'] ?? '0.00',
      product: Product.fromJson(json['product'] ?? {}),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String? image;
  final String price;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      image: json['image'] ?? '',
      price: json['price'] ?? '0.00',
    );
  }
}