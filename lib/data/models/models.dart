import 'package:armaan_mini_market/data/models/product_varient_value_model.dart';
import 'package:get/get.dart';

class Models {
  final int id;
  final int shopId;
  final int productId;
  final String price;
  final String type;
  final int popular;
  final int discount;
  final String discountType;
  final String discountValue;
  final String createdAt;
  final String updatedAt;
  final double? promotionPrice;
  final ProductModel product;
  final List<ServiceModel> services;
  final WishlistItem? wishlistItem;

  Models({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.price,
    required this.type,
    required this.popular,
    required this.discount,
    required this.discountType,
    required this.discountValue,
    required this.createdAt,
    required this.updatedAt,
    required this.promotionPrice,
    required this.product,
    required this.services,
    this.wishlistItem,
  });

  factory Models.fromJson(Map<String, dynamic> json) {
    return Models(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? 0,
      productId: json['product_id'] ?? 0,
      price: json['price'] ?? '0.0',
      type: json['type'] ?? '',
      popular: json['popular'] ?? 0,
      discount: json['discount'] ?? 0,
      discountType: json['discount_type'] ?? '',
      discountValue: json['discount_value'] ?? '0',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      promotionPrice: json['promotion_price'] != null
          ? double.tryParse(json['promotion_price'].toString())
          : null,
      services: json['services'] != null
          ? (json['services'] as List)
              .map((service) => ServiceModel.fromJson(service))
              .toList()
          : [],
      product: json != null
          ? ProductModel.fromJson(json)
          : ProductModel.defaultProduct(),
      wishlistItem:
          json['product'] != null && json['product']['wishlist_item'] != null
              ? WishlistItem.fromJson(json['product']['wishlist_item'])
              : null,
    );
  }
}

class ProductModel {
  final int id;
  final String type;
  final String name;
  final int categoryId;
  final int? subcategoryId;
  final String? description;
  final String image;
  final String packaging;
  final String price;
  final int status;
  final String createdAt;
  final String updatedAt;
  final int popular;
  final int discount;
  final CategoryModel category;
  final CartItem? cartItem;
  final WishlistItem? wishlistItem;
  List<ProductVariant> variants;

  ProductModel({
    required this.id,
    required this.name,
    required this.type,
    required this.categoryId,
    this.subcategoryId,
    this.description,
    required this.image,
    required this.packaging,
    required this.price,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.popular,
    required this.discount,
    required this.category,
    required this.variants,
    this.cartItem,
    this.wishlistItem,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    List<ProductVariant> variantList = [];

    if (json["variants"] != null &&
        json["variants"] is List &&
        (json["variants"] as List).isNotEmpty) {
      variantList = (json["variants"] as List)
          .map((v) => ProductVariant.fromJson(v))
          .toList();
    }
    print("variant list lenght ${variantList.length}");
    return ProductModel(
        id: json['id'] ?? 0,
        type: json['type'] ?? '',
        name: json['name'] ?? 'Unknown',
        categoryId: json['category_id'] ?? 0,
        subcategoryId: json['subcategory_id'],
        description: json['description'],
        image: json['image'] ?? '',
        packaging: json['packaging'] ?? '',
        price: json['price'] ?? '0.0',
        status: json['status'] ?? 0,
        createdAt: json['created_at'] ?? '',
        updatedAt: json['updated_at'] ?? '',
        popular: json['popular'] ?? 0,
        discount: json['discount'] ?? 0,
        category: json['category'] != null
            ? CategoryModel.fromJson(json['category'])
            : CategoryModel.defaultCategory(),
        cartItem: json['cart_item'] != null
            ? CartItem.fromJson(json['cart_item'])
            : null,
        wishlistItem: json['wishlist_item'] != null
            ? WishlistItem.fromJson(json['wishlist_item'])
            : null,
        variants: variantList);
  }
  factory ProductModel.defaultProduct() {
    return ProductModel(
        id: 0,
        name: 'Unknown',
        type: 'Unknown',
        categoryId: 0,
        subcategoryId: null,
        description: null,
        image: '',
        packaging: '',
        price: '0.0',
        status: 0,
        createdAt: '',
        updatedAt: '',
        popular: 0,
        discount: 0,
        category: CategoryModel.defaultCategory(),
        variants: []);
  }
}

class WishlistItem {
  final int id;
  final int shopId;
  final int userId;
  final String type;
  final int productId;
  final String createdAt;
  final String updatedAt;

  WishlistItem({
    required this.id,
    required this.shopId,
    required this.userId,
    required this.type,
    required this.productId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      type: json['type'] ?? '',
      productId: json['product_id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class CartItem {
  final int id;
  final int cartId;
  final int productId;
  final int quantity;
  final double price;
  final bool? isPromotion;
  final int? promotionItemId;
  final DateTime createdAt;
  final DateTime updatedAt;

  CartItem({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.isPromotion,
    this.promotionItemId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      cartId: json['cart_id'] ?? 0,
      productId: json['product_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      price: double.tryParse(json['price'] ?? '0.0') ?? 0.0,
      isPromotion:
          json['is_promotion'] != null ? json['is_promotion'] as bool : null,
      promotionItemId: json['promotion_item_id'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class CategoryModel {
  final int id;
  final String name;
  final String type;
  final String? description;
  final String image;
  final int status;
  final String createdAt;
  final String updatedAt;
  final int popular;
  final bool isSubCategories;
  final List<SubcategoryModel> subCategory;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    required this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.popular,
    required this.isSubCategories,
    required this.subCategory,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      type: json['type'] ?? '',
      description: json['description'],
      image: json['image'] ?? '',
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      popular: json['popular'] ?? 0,
      isSubCategories: json['is_sub_categories'] ?? false,
      subCategory: json['sub_category'] != null
          ? (json['sub_category'] as List)
              .map((subCat) => SubcategoryModel.fromJson(subCat))
              .toList()
          : [],
    );
  }

  factory CategoryModel.defaultCategory() {
    return CategoryModel(
      id: 0,
      name: 'Unknown',
      type: 'Unknown',
      description: null,
      image: '',
      status: 0,
      createdAt: '',
      updatedAt: '',
      popular: 0,
      isSubCategories: false,
      subCategory: [],
    );
  }
}

class SubcategoryModel {
  final int id;
  final String type;
  final String name;
  final int categoryId;
  final String? description;
  final String? image;
  final int status;
  final String createdAt;
  final String updatedAt;

  SubcategoryModel({
    required this.id,
    required this.type,
    required this.name,
    required this.categoryId,
    this.description,
    this.image,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubcategoryModel.fromJson(Map<String, dynamic> json) {
    return SubcategoryModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      name: json['name'] ?? 'Unknown',
      categoryId: json['category_id'] ?? 0,
      description: json['description'],
      image: json['image'],
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

class ServiceModel {
  final int id;
  final int shopId;
  final String name;
  final String? description;
  final int active;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Pivot pivot;

  ServiceModel({
    required this.id,
    required this.shopId,
    required this.name,
    this.description,
    required this.active,
    this.createdAt,
    this.updatedAt,
    required this.pivot,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      active: json['active'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
      pivot: Pivot.fromJson(json['pivot']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shop_id': shopId,
      'name': name,
      'description': description,
      'active': active,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'pivot': pivot.toJson(),
    };
  }
}

class Pivot {
  final int productId;
  final int serviceId;
  final String price;

  Pivot({
    required this.productId,
    required this.serviceId,
    required this.price,
  });

  factory Pivot.fromJson(Map<String, dynamic> json) {
    return Pivot(
      productId: json['product_id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      price: json['price'] ?? '0.0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'service_id': serviceId,
      'price': price,
    };
  }
}
