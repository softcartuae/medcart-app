class VariantValue {
  final int id;
  final int variantId;
  final Attribute attribute;
  final AttributeValue attributeValue;
  final Variant variant;

  VariantValue({
    required this.id,
    required this.variantId,
    required this.attribute,
    required this.attributeValue,
    required this.variant,
  });

  factory VariantValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return VariantValue(
        id: 0,
        variantId: 0,
        attribute: Attribute.fromJson(null),
        attributeValue: AttributeValue.fromJson(null),
        variant: Variant.fromJson(null),
      );
    }

    return VariantValue(
      id: json['id'] ?? 0,
      variantId: json['variant_id'] ?? 0,
      attribute: Attribute.fromJson(json['attribute']),
      attributeValue: AttributeValue.fromJson(json['attribute_value']),
      variant: Variant.fromJson(json['variant']),
    );
  }
}

class Variant {
  final int id;
  final String sku;
  final double price;

  Variant({
    required this.id,
    required this.sku,
    required this.price,
  });

  factory Variant.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return Variant(id: 0, sku: '', price: 0.0);
    }

    return Variant(
      id: json['id'] ?? 0,
      sku: json['sku']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class AttributeValue {
  final int id;
  final int attributeId;
  final String value;

  AttributeValue({
    required this.id,
    required this.attributeId,
    required this.value,
  });

  factory AttributeValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AttributeValue(id: 0, attributeId: 0, value: '');
    }

    return AttributeValue(
      id: json['id'] ?? 0,
      attributeId: json['attribute_id'] ?? 0,
      value: json['value']?.toString() ?? '',
    );
  }
}

class Attribute {
  final int id;
  final String name;

  Attribute({
    required this.id,
    required this.name,
  });

  factory Attribute.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return Attribute(id: 0, name: '');
    }

    return Attribute(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }
}
