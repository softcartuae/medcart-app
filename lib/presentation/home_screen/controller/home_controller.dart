import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:intl/intl.dart';
import '../../../Promotion_Single/Single_Controller.dart';
import '../../../data/apiClient/api_service.dart';
import '../../../data/models/aj_models.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/models.dart';
import '../../../data/models/most_popular_model.dart';
import '../../../data/models/promotion_model.dart';
import '../../Cart/cart_controller.dart';
import 'package:http/http.dart' as http;

import '../models/promModel.dart';

class HomeController extends GetxController {
  var categories = <Category>[].obs;
  // var categories12 = <Category>[].obs;
  var popularProducts = <Models>[].obs;
  var discountProducts = <Models>[].obs;
  var popularCategories = <MostCategory>[].obs;
  var promotionsList = <Promotion>[].obs;
  var ajProducts = <AjProduct>[].obs;
  var isLoading = true.obs;
  var selectedIndex = 0.obs;
  var currentIndex = 0.obs;
  var isLaundrySelected = false.obs;
  var isAjSelected = false.obs;
  var isOfferSelected = false.obs;
  var isGrocerySelected = false.obs;
  final ApiService _apiService = ApiService();
  final CartController cartController = Get.put(CartController());
  var promotions = <Promotion>[].obs;
  var errorMessage = ''.obs;
  var isMenuOpen = false.obs;
  var promotionResponse = Rxn<PromotionSingle>();
  RxList<int> wishlist = <int>[].obs;
  final error = RxString('');

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchSingle();
    });
    final String? selectedButton = GetStorage().read('selectedButton');
    print('Selected Button: $selectedButton'); // Debugging

    switch (selectedButton) {
      case 'grocery':
        fetchCategories();
        fetchSingle();
        break;
      case 'laundry':
        fetchLaundry();
        break;
      case 'promotion':
        fetchPromotions();
        break;
      case 'aj':
        fetchAjProducts();
        break;
      default:
        // Default to grocery if no value is stored
        fetchCategories();
        GetStorage().write('selectedButton', 'grocery');
    }
  }

  Future<void> fetchCategories() async {
    try {
      final categoryList = await _apiService.fetchCategories();
      categories.value = categoryList;
    } catch (e) {
      print('Error fetching categories: $e');
    } finally {
      isLoading.value = false;
    }
    selectedIndex.value = 0;
    isLaundrySelected.value = false;
    isOfferSelected.value = false;
    isAjSelected.value = false;
    isGrocerySelected.value = true;
    updateSelectedState(0);
    //cartController.selectedType.value = 'grocery';
  }

  Future<void> fetchLaundry() async {
    try {
      final categoryList = await _apiService.fetchLaundryCategories();
      categories.value = categoryList;
    } catch (e) {
      print('Error fetching categories: $e');
    } finally {
      isLoading.value = false;
    }
    selectedIndex.value = 1;
    isLaundrySelected.value = true;
    isAjSelected.value = false;
    isOfferSelected.value = false;
    isGrocerySelected.value = false;
    //cartController.selectedType.value = 'laundry';
  }

  Future<void> fetchPromotions() async {
    final String type = GetStorage().read('selectedButton') ?? 'grocery';
    final String? selectedShopId = GetStorage().read('selected_shop_id');

    if (selectedShopId == null) {
      print('No shop selected');
      isLoading(false);
      return;
    }

    try {
      isLoading(true);
      final url = Uri.parse('${Api.ApiUrl}/promotions?shop_id=$selectedShopId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final promotionsData = (jsonResponse['data'] as List)
            .map((item) => Promotion.fromJson(item))
            .toList();

        final now = DateTime.now();
        final dateFormatter = DateFormat('dd/MM/yyyy');

        final activePromotions = promotionsData.where((promotion) {
          try {
            final endDate = dateFormatter.parse(promotion.end);
            return endDate.isAfter(now);
          } catch (e) {
            print('Invalid date format for promotion: ${promotion.end}');
            return false; // Exclude promotions with invalid dates
          }
        }).toList();
        promotionsList.assignAll(activePromotions);
        if (activePromotions.isNotEmpty) {
          final promotionId = activePromotions.first.promotionId;
          print('Promotion ID: $promotionId');
        }
      } else {
        print('Failed to load promotions: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching promotions: $e");
    } finally {
      isLoading(false);
    }

    isLaundrySelected.value = false;
    isOfferSelected.value = true;
    isGrocerySelected.value = false;
    isAjSelected.value = false;
    selectedIndex.value = 2;
  }

  Future<void> fetchPopularProductsBasedOnToken() async {
    final String? token =
        GetStorage().read('access_token'); // Fetch token from storage

    try {
      if (token != null) {
        final popularProductsList = await _apiService.fetchPopularProducts();
        popularProducts.value = popularProductsList;
      } else {
        final popularProductsList =
            await _apiService.fetchPopularProductstoken();
        popularProducts.value = popularProductsList;
      }
    } catch (e) {
      print("Error fetching popular products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPopularProducts() async {
    try {
      final popularProductsList = await _apiService.fetchPopularProducts();
      popularProducts.value = popularProductsList;
    } catch (e) {
      print("Error fetching popular products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPopularProductstoken() async {
    try {
      final popularProductsList = await _apiService.fetchPopularProductstoken();
      popularProducts.value = popularProductsList;
    } catch (e) {
      print("Error fetching popular products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDiscountProducts() async {
    try {
      final discountProductsList = await _apiService.fetchDiscountProducts();
      discountProducts.value = discountProductsList;
    } catch (e) {
      print("Error fetching discount products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPopularCategories() async {
    try {
      final popularCategoriesList = await _apiService.fetchPopularCategories();
      popularCategories.value = popularCategoriesList;
    } catch (e) {
      print("Error fetching popular categories: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAjProducts() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse("${Api.ApiUrl}/products/aj"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          List<dynamic> productList = data['data'];
          ajProducts.value = productList
              .map((product) => AjProduct.fromJson(product))
              .toList();
        } else {
          Get.snackbar('Error', 'Failed to load products');
        }
      } else {
        Get.snackbar('Error', 'Failed to connect to the API');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
    isLaundrySelected.value = false;
    isOfferSelected.value = false;
    isGrocerySelected.value = false;
    isAjSelected.value = true;
    selectedIndex.value = 3;
  }

  Future<void> fetchSingle() async {
    try {
      isLoading(true);
      error('');

      final String? selectedShopId = GetStorage().read('selected_shop_id');
      final token = GetStorage().read('access_token');

      if (selectedShopId == null) {
        print('No shop selected');
        isLoading(false);
        return;
      }

      final response = await http.get(
        Uri.parse('${Api.ApiUrl}/promotions-single?shop_id=$selectedShopId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print(response.request);
        final jsonData = jsonDecode(response.body);
        promotionResponse.value = PromotionSingle.fromJson(jsonData);

        if (promotionResponse.value!.data.isEmpty) {
          error('No promotions available');
        }
      } else {
        throw Exception('Failed to load promotions: ${response.statusCode}');
      }
    } catch (e) {
      error(e.toString());
      print('Error fetching promotions: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchWishlist() async {
    try {
      final String? token = GetStorage().read('access_token');
      final String type = GetStorage().read('selectedButton') ?? 'grocery';
      final String? selectedShopId = GetStorage().read('selected_shop_id');

      if (selectedShopId == null) {
        print('No shop selected');
        return;
      }

      final response = await http.get(
        Uri.parse("${Api.ApiUrl}/wishlists?shop_id=$selectedShopId&type=$type"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        List<dynamic> data = jsonData['data'];

        wishlist.value =
            data.map<int>((item) => item['product_id'] as int).toList();
        print('Wishlist fetched: ${wishlist.value}');
      } else {
        print('Failed to load wishlist: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching wishlist: $e');
    }
  }

  // Toggle wishlist status (add or remove)
  Future<void> toggleWishlist(int productId, bool isAlreadyWishlisted) async {
    final String type = GetStorage().read('selectedButton') ?? 'grocery';
    final String? selectedShopId = GetStorage().read('selected_shop_id');
    final token = GetStorage().read('access_token');

    final String apiUrl = isAlreadyWishlisted
        ? "${Api.ApiUrl}/wishlists/remove"
        : "${Api.ApiUrl}/wishlists";

    final Map<String, dynamic> body = {
      "type": type,
      "shop_id": selectedShopId,
      "product_id": productId,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );
      print("Body$body");
      if (response.statusCode == 200) {
        print("BodySuc$body");
        if (isAlreadyWishlisted) {
          wishlist.remove(productId); // Remove from wishlist
        } else {
          wishlist.add(productId); // Add to wishlist
        }
        print('Wishlist updated: ${wishlist.value}');
      } else {
        print('Failed to update wishlist: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // bool isProductInWishlist(int productId) {
  //   print('Checking if product $productId is in wishlist: ${wishlist.contains(productId)}'); // Log the check
  //   return wishlist.contains(productId);
  // }
  Future<void> refreshData() async {
    isLoading.value = true;

    if (selectedIndex.value == 3) {
      await fetchAjProducts();
    } else if (selectedIndex.value == 2) {
      await fetchPromotions();
    } else if (selectedIndex.value == 1) {
      await fetchLaundry();
    } else {
      await fetchSingle();
      await fetchCategories();
    }

    isLoading.value = false;
  }

  void updateSelectedState(int index) {
    selectedIndex.value = index;
    isGrocerySelected.value = index == 0;
    isLaundrySelected.value = index == 1;
    isOfferSelected.value = index == 2;
    isAjSelected.value = index == 3;
  }

  void toggleMenu() {
    isMenuOpen.value = !isMenuOpen.value;
  }
}
