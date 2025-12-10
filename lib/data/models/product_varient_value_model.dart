class ProductVariant {
  final int id;
  final String sku;
  final double price;
  final int stock;
  final List<VariantValue> values;

  ProductVariant({
    required this.id,
    required this.sku,
    required this.price,
    required this.stock,
    required this.values,
  });

  factory ProductVariant.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return ProductVariant(
        id: 0,
        sku: "",
        price: 0.0,
        stock: 0,
        values: [],
      );
    }

    

    return ProductVariant(
      id: json["id"] ?? 0,
      sku: json["sku"]?.toString() ?? "",
      price: double.tryParse(json["price"]?.toString() ?? "0") ?? 0.0,
      stock: json["stock"] ?? 0,
      values: (json["values"] is List && (json["values"] as List).isNotEmpty)
          ? (json["values"] as List)
              .map((v) => VariantValue.fromJson(v))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "sku": sku,
      "price": price.toStringAsFixed(2),
      "stock": stock,
      "values": values.map((v) => v.toMap()).toList(),
    };
  }



}

class VariantValue {
  final int id;
  final Attribute attribute;
  final AttributeValue attributeValue;

  VariantValue({
    required this.id,
    required this.attribute,
    required this.attributeValue,
  });

  factory VariantValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return VariantValue(
        id: 0,
        attribute: Attribute.fromJson(null),
        attributeValue: AttributeValue.fromJson(null),
      );
    }

    return VariantValue(
      id: json["id"] ?? 0,
      attribute: Attribute.fromJson(json["attribute"]),
      attributeValue: AttributeValue.fromJson(json["attribute_value"]),
    );
  }
    Map<String, dynamic> toMap() {
    return {
      "id": id,
      "attribute": attribute.toMap(),
      "attribute_value": attributeValue.toMap(),
    };
  }
}

class Attribute {
  final int id;
  final String name;

  Attribute({required this.id, required this.name});

  factory Attribute.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Attribute(id: 0, name: "");

    return Attribute(
      id: json["id"] ?? 0,
      name: json["name"]?.toString() ?? "",
    );
  }
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
    };
  }
}

class AttributeValue {
  final int id;
  final String value;

  AttributeValue({required this.id, required this.value});

  factory AttributeValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) return AttributeValue(id: 0, value: "");

    return AttributeValue(
      id: json["id"] ?? 0,
      value: json["value"]?.toString() ?? "",
    );
  }
   Map<String, dynamic> toMap() {
    return {
      "id": id,
      "value": value,
    };
  }
}
