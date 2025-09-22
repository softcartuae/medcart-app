class BrandProduct {
  final int id;
  final int shopId;
  final String? name;
  final String? description;
  final String? image;
  final bool? status; // changed from int? to bool?
  final String? createdAt;
  final String? updatedAt;
  final List<BrandItem> items;

  BrandProduct({
    required this.id,
    required this.shopId,
    this.name,
    this.description,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
    required this.items,
  });

  factory BrandProduct.fromJson(Map<String, dynamic> json) {
    return BrandProduct(
      id: json['id'],
      shopId: json['shop_id'],
      name: json['name'],
      description: json['description'],
      image: json['image'],
      status: json['status'], // now bool
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      items: (json['items'] as List)
          .map((e) => BrandItem.fromJson(e))
          .toList(),
    );
  }
}


class BrandItem {
  final int id;
  final int productId;
  final Product product;

  BrandItem({
    required this.id,
    required this.productId,
    required this.product,
  });

  factory BrandItem.fromJson(Map<String, dynamic> json) {
    return BrandItem(
      id: json['id'],
      productId: json['product_id'],
      product: json['product'] != null
          ? Product.fromJson(json['product'])
          : throw Exception("Product field is null in BrandItem"),

    );
  }
}

class Product {
  final int id;
  final String? type;
  final String? name;
  final String? barcode;
  final String? packaging;
  final int? categoryId;
  final String? description;
  final String? image;
  final String? price;
  final int? status;
  final String? createdAt;
  final String? updatedAt;
  final int? subcategoryId;
  final dynamic wishlistItem;

  Product({
    required this.id,
    this.type,
    this.name,
    this.barcode,
    this.packaging,
    this.categoryId,
    this.description,
    this.image,
    this.price,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.subcategoryId,
    this.wishlistItem
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      barcode: json['barcode'],
      packaging: json['packaging'],
      categoryId: json['category_id'],
      description: json['description'],
      image: json['image'],
      price: json['price'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      subcategoryId: json['subcategory_id'],
      wishlistItem: json['wishlist_item'],
    );
  }
}
