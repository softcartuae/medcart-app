class CartItem {
  final int productId;
  final String name;
  final String? price;
  final String? image;
  final int quantity;
  final int? promotionItemId;
  final List<Service>? services;

  CartItem({
    required this.productId,
    required this.name,
    this.price,
    this.image,
    required this.quantity,
    this.promotionItemId,
    this.services,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['product_id'],
      name: json['name'],
      price: json['price'],
      image: json['image'],
      quantity: json['quantity'],
      promotionItemId: json['promotion_item_id'],
      services: json['services'] != null
          ? (json['services'] as List)
          .map((service) => Service.fromJson(service))
          .toList()
          : null,
    );
  }
}

class Service {
  final int id;
  final int cartItemId;
  final int serviceId;
  final String price;
  final String createdAt;
  final String updatedAt;
  final ServiceDetails? serviceDetails;

  Service({
    required this.id,
    required this.cartItemId,
    required this.serviceId,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    this.serviceDetails,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      cartItemId: json['cart_item_id'],
      serviceId: json['service_id'],
      price: json['price'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      serviceDetails: json['service'] != null
          ? ServiceDetails.fromJson(json['service'])
          : null,
    );
  }
}

class ServiceDetails {
  final int id;
  final String name;
  final String? description;
  final int active;

  ServiceDetails({
    required this.id,
    required this.name,
    this.description,
    required this.active,
  });

  factory ServiceDetails.fromJson(Map<String, dynamic> json) {
    return ServiceDetails(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      active: json['active'],
    );
  }
}

class CartData {
  final List<CartItem> items;
  final String totalAmount;
  final String totalQuantity;
  final String deliveryCharge;

  CartData({
    required this.items,
    required this.totalAmount,
    required this.totalQuantity,
    required this.deliveryCharge,
  });

  factory CartData.fromJson(Map<String, dynamic> json) {
    return CartData(
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      totalAmount: json['total_amount'],
      totalQuantity: json['total_quantity'].toString(),
      deliveryCharge: json['delivery_charge'].toString(),
    );
  }
}
