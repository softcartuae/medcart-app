// product_model.dart

class DiscountProductsResponse {
  final bool success;
  final List<DiscountProduct> data;

  DiscountProductsResponse({required this.success, required this.data});

  factory DiscountProductsResponse.fromJson(Map<String, dynamic> json) {
    return DiscountProductsResponse(
      success: json['success'],
      data: List<DiscountProduct>.from(
        json['data'].map((x) => DiscountProduct.fromJson(x)),
      ),
    );
  }
}

class DiscountProduct {
  final int id;
  final int shopId;
  final String? image;
  final List<DiscountItem> items;

  DiscountProduct({
    required this.id,
    required this.shopId,
    this.image,
    required this.items,
  });

  factory DiscountProduct.fromJson(Map<String, dynamic> json) {
    return DiscountProduct(
      id: json['id'],
      shopId: json['shop_id'],
      image: json['image'],
      items: List<DiscountItem>.from(
        json['items'].map((x) => DiscountItem.fromJson(x)),
      ),
    );
  }
}

class DiscountItem {
  final int id;
  final Product product;

  DiscountItem({required this.id, required this.product});

  factory DiscountItem.fromJson(Map<String, dynamic> json) {
    return DiscountItem(
      id: json['id'],
      product: Product.fromJson(json['product']),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String image;
  final String price;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      price: json['price'] ?? '0.00',
    );
  }
}
