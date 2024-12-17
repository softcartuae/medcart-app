import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get_storage/get_storage.dart';

class CartController extends GetxController {
  var cartItems = <Map<String, dynamic>>[].obs;
  var quantity = 1.obs;

  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  void loadCart() {
    var storedCart = box.read('cartItems');
    if (storedCart != null) {
      cartItems.value = List<Map<String, dynamic>>.from(storedCart);
    }
  }

  void saveCart() {
    box.write('cartItems', cartItems);
  }

  void addToCart(String name, String image, String price, int quantity) {
    int index = cartItems.indexWhere((item) => item['name'] == name);
    if (index >= 0) {
      cartItems[index]['quantity'] += quantity;
    } else {
      cartItems.add({
        'name': name,
        'image': image,
        'price': price,
        'quantity': quantity,
      });
    }
    saveCart();
  }


  void removeItem(int index) {
    cartItems.removeAt(index);
    saveCart();
  }

  void decreaseQuantity(int index) {
    if (cartItems[index]['quantity'] > 1) {
      cartItems[index]['quantity']--;
      cartItems.refresh(); // Notify listeners about changes
      saveCart();
    }
  }

  void increaseQuantity(int index) {
    cartItems[index]['quantity']++;
    cartItems.refresh(); // Notify listeners about changes
    saveCart();
  }

  double calculateSubtotal() {
    return cartItems.fold(0, (sum, item) {
      return sum + (double.parse(item['price']) * item['quantity']);
    });
  }
  double calculateGrandTotal() {
    double subtotal = calculateSubtotal();
    double shipping = 100.0; // Fixed shipping cost
    double tax = 40.0;       // Fixed tax cost
    return subtotal + shipping + tax;
  }

}
