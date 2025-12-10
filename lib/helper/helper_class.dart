import 'dart:ui';

import 'package:armaan_mini_market/data/models/product_varient_value_model.dart';

class HelperClass {
  static Color parseColor(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor"; // add opacity if not provided
    }
    return Color(int.parse(hexColor, radix: 16));
  }

  static String getAttributeValue(
      ProductVariant variant, String attributeName) {
    try {
      final match = variant.values.firstWhere(
        (v) => v.attribute.name.toLowerCase() == attributeName.toLowerCase(),
        orElse: () => VariantValue(
          id: 0,
          attribute: Attribute(id: 0, name: ''),
          attributeValue: AttributeValue(id: 0, value: ''),
        ),
      );

      return match.attributeValue.value;
    } catch (_) {
      return '';
    }
  }

  static String getAttributeName(
      ProductVariant variant, String attributeName) {
    try {
      final match = variant.values.firstWhere(
        (v) => v.attribute.name.toLowerCase() == attributeName.toLowerCase(),
        orElse: () => VariantValue(
          id: 0,
          attribute: Attribute(id: 0, name: ''),
          attributeValue: AttributeValue(id: 0, value: ''),
        ),
      );

      return match.attributeValue.value;
    } catch (_) {
      return '';
    }
  }
}
