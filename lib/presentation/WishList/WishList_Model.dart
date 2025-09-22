
class WishlistItem {
  final int id;
  final int shopId;
  final int userId;
  final int productId;
  final String createdAt;
  final Product product;

  WishlistItem({
    required this.id,
    required this.shopId,
    required this.userId,
    required this.productId,
    required this.createdAt,
    required this.product,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'],
      shopId: json['shop_id'],
      userId: json['user_id'],
      productId: json['product_id'],
      createdAt: json['created_at'],
      product: Product.fromJson(json['product']),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String barcode;
  final String packaging;
  final String image;
  final double price;

  Product({
    required this.id,
    required this.name,
    required this.barcode,
    required this.packaging,
    required this.image,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      barcode: json['barcode'] ?? '',
      packaging: json['packaging'] ?? '',
      image: json['image'] ?? '',
      price: double.parse(json['price']),
    );
  }
}