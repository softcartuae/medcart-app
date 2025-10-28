import 'dart:convert';

import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/products_detail/ProductDetail.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

import '../../data/apiClient/api.dart';
import '../../data/models/ProductDetail_model.dart';

class ScannerController extends GetxController {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  MobileScannerController? mobileScannerController;
  var qrText = ''.obs;
  var isFlashlightOn = false.obs;
  var isLoading = false.obs;
  var productDetails = ''.obs;
  var productData = Rxn<ProductResponse>();

  @override
  void onInit() {
    super.onInit();
    mobileScannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void onClose() {
    mobileScannerController?.dispose();
    super.onClose();
  }

  void toggleFlashlight() {
    if (mobileScannerController != null) {
      isFlashlightOn.toggle();
      mobileScannerController!.toggleTorch();
    }
  }

  void onDetect(BarcodeCapture capture) async {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final scannedBarcode = barcodes.first.rawValue ?? '';

      // Prevent duplicate scanning
      // if (qrText.value == scannedBarcode) return;

      qrText.value = scannedBarcode;

      if (qrText.value.isNotEmpty) {
        isLoading.value = true;

        try {
          ProductResponse? product = await fetchProductDetails(qrText.value);

          if (product != null && product.success && product.data != null) {
            productData.value = product;
            Get.to(() => ProductDetail(productId: product.data.product.id));
          } else {
            Get.snackbar(
              'Error',
              'No product found with this barcode',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            );
          }
        } catch (e) {
          Get.snackbar(
            'Error',
            'Failed to fetch product details: ${e.toString()}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.primary,
            colorText: Colors.white,
          );
        } finally {
          isLoading.value = false;
        }
      }
    }
  }

  Future<ProductResponse?> fetchProductDetails(String barcode) async {
    isLoading.value = true;
    final String apiUrl = '${Api.ApiUrl}/products/$barcode';
    final String? token = GetStorage().read('access_token');
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print(response.request);
      if (response.statusCode == 200) {
        print(response.request);
        print("Body:${response.body}");
        final decodedJson = jsonDecode(response.body);
        final product = ProductResponse.fromJson(decodedJson);
        productDetails.value = response.body;
        return product;
      } else {
        // Get.snackbar(
        //   'Error',
        //   'Failed to fetch product details. Status Code: ${response.statusCode}',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: AppColors.primary,
        //   colorText: Colors.white,
        // );
        return null; // Return null on failure
      }
    } catch (e) {
      // Get.snackbar(
      //   'Error',
      //   'An error occurred: $e',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: AppColors.primary,
      //   colorText: Colors.white,
      // );
      return null;
    } finally {
      isLoading.value = false; // Stop loading
    }
  }
}
