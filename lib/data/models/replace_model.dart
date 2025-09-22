class ResponseModel {
  final bool success;
  final ReplaceOrder data;

  ResponseModel({required this.success, required this.data});

  factory ResponseModel.fromJson(Map<String, dynamic> json) {
    return ResponseModel(
      success: json['success'],
      data: ReplaceOrder.fromJson(json['data']),
    );
  }
}

class ReplaceOrder {
  final int id;
  final int orderId;
  final int productId;
  final int quantity;
  final String? price; // Change to nullable String
  final String status;
  final Product product;
  final List<ReplacementItem> replaceItems;

  ReplaceOrder({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    this.price, // Change to nullable String
    required this.status,
    required this.product,
    required this.replaceItems,
  });

  factory ReplaceOrder.fromJson(Map<String, dynamic> json) {
    var replaceItemsFromJson = json['replace_items'] as List;
    List<ReplacementItem> replacementItemsList =
    replaceItemsFromJson.map((i) => ReplacementItem.fromJson(i)).toList();

    return ReplaceOrder(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      price: json['price'], // Can be null
      status: json['status'],
      product: Product.fromJson(json['product']),
      replaceItems: replacementItemsList,
    );
  }
}

class Product {
  final int id;
  final String type;
  final String name;
  final String barcode;
  final String packaging;
  final int categoryId;
  final int? subcategoryId;
  final String? description;
  final String image;
  final String price; // Keep price as non-nullable
  final int status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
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
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      barcode: json['barcode'],
      packaging: json['packaging'],
      categoryId: json['category_id'],
      subcategoryId: json['subcategory_id'],
      description: json['description'],
      image: json['image'],
      price: json['price'] ?? '', // Provide a default empty string if null
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

class ReplacementItem {
  final int id;
  final int shopId;
  final int itemId;
  final int replacementItemId;
  final int confirm;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Product product;

  ReplacementItem({
    required this.id,
    required this.shopId,
    required this.itemId,
    required this.replacementItemId,
    required this.confirm,
    required this.createdAt,
    required this.updatedAt,
    required this.product,
  });

  factory ReplacementItem.fromJson(Map<String, dynamic> json) {
    return ReplacementItem(
      id: json['id'],
      shopId: json['shop_id'],
      itemId: json['item_id'],
      replacementItemId: json['replacement_item_id'],
      confirm: json['confirm'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      product: Product.fromJson(json['product']),
    );
  }
}
