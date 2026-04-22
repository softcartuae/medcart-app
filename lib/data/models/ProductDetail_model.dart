import 'package:armaan_mini_market/data/models/product_varient_value_model.dart';

class ProductResponse {
  bool success;
  ProductData data;
  List<SimiliarProducts> similiarProducts;

  ProductResponse({
    required this.success,
    required this.data,
    required this.similiarProducts,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      success: json['success'] ?? false,
      data: ProductData.fromJson(json['data']),

      similiarProducts: (json['similar_products'] as List?)
              ?.map((x) => SimiliarProducts.fromJson(x))
              .toList() ??
          [],
    );
  }
}

class ProductData {
  int id;
  int shopId;
  int productId;
  String price;
  int? popular;
  String? discount;
  String? discountType;
  String? discountValue;
  String? createdAt;
  String? updatedAt;
  String? promotionPrice;
  Product product;

  ProductData({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.price,
    this.popular,
    this.discount,
    this.discountType,
    this.discountValue,
    this.createdAt,
    this.updatedAt,
    this.promotionPrice,
    required this.product,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? 0,
      productId: json['id'] ?? 0,
      price: json['price']?.toString() ?? '',
      popular: json['popular'] is int
          ? json['popular']
          : (json['popular'] is String
              ? int.tryParse(json['popular'])
              : null), // Convert to String
      discount: json['discount']?.toString(),
      discountType: json['discount_type'],
      discountValue: json['discount_value']?.toString(),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      promotionPrice: json['promotion_price']?.toString(), // Convert to String
      product: Product.fromJson(json),
    );
  }
}

class Product {
  int id;
  String type;
  String name;
  String barcode;
  String packaging;
  int categoryId;
  String? subcategoryId;
  String? description;
  String image;
  String price;
  int status;
  String createdAt;
  String updatedAt;
  Category category;
  List<ProductVariant> variants;

  Product(
      {required this.id,
      required this.type,
      required this.name,
      required this.barcode,
      required this.packaging,
      required this.categoryId,
      this.subcategoryId,
      this.description,
      required this.image,
      required this.price,
      required this.status,
      required this.createdAt,
      required this.updatedAt,
      required this.category,
      required this.variants});

  factory Product.fromJson(Map<String, dynamic> json) {
    List<ProductVariant> variantList = [];

    if (json["variants"] != null &&
        json["variants"] is List &&
        (json["variants"] as List).isNotEmpty) {
      variantList = (json["variants"] as List)
          .map((v) => ProductVariant.fromJson(v))
          .toList();
    }

    return Product(
        id: json['id'] ?? 0,
        type: json['type'] ?? '',
        name: json['name'] ?? '',
        barcode: json['barcode'] ?? '',
        packaging: json['packaging'] ?? '',
        categoryId: json['category_id'] ?? 0,
        subcategoryId: json['subcategory_id']?.toString(), // Convert to String
        description: json['description'],
        image: json['image'] ?? '',
        price: json['price']?.toString() ?? '', // Convert to String
        status: json['status'] ?? 0,
        createdAt: json['created_at'] ?? '',
        updatedAt: json['updated_at'] ?? '',
        category: Category.fromJson(json['category']),
        variants: variantList);
  }
}

class SimiliarProducts {
  final int? id;
  final String?  name;
  final String? image;

  SimiliarProducts({required this.id, required this.name, required this.image});

  factory SimiliarProducts.fromJson(Map<String, dynamic> json) {
    return SimiliarProducts(
      id: json['id'] as int?,
      name: json['name'] as String?,
      image: json['image'] as String?,
    );
  }
}

class Category {
  int id;
  String name;
  String type;
  String? description;
  String? image;
  int status;
  String createdAt;
  String updatedAt;
  int popular;
  bool isSubCategories;
  List<dynamic> subCategory;

  Category({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.popular,
    required this.isSubCategories,
    required this.subCategory,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      description: json['description']?.toString(),
      image: json['image'],
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      popular: json['popular'] ?? 0,
      isSubCategories: json['is_sub_categories'] ?? false,
      subCategory: json['sub_category'] ?? [],
    );
  }
}
