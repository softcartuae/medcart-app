
import '../data/models/ProductDetail_model.dart';

class HelperClass {

 static List<String> getColorsORSizeList(Product product,String filterValue) {
  return product.variantValues
      .where((v) => v.attribute.name.toLowerCase() == filterValue)
      .map((v) => v.attributeValue.value)
      .toSet()            // remove duplicates
      .toList();
}


}