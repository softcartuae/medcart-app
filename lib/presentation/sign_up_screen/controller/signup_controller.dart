import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../data/apiClient/api.dart';
import '../../../data/models/register_model.dart';
import '../../Cart/cart_controller.dart';
import '../../OTP Field/otp_field.dart';
import '../../bottomnav/page/bottom_nav.dart';

class SignupController extends GetxController {
  RxBool isChecked = false.obs;
  RxBool obsecure = true.obs;
  RxBool obsecureConfirm = true.obs;
  var showAlert = false.obs;
  var showOtpField = false.obs;
  var isLoading = false.obs;
  var selectedCountryCode = ''.obs;
  var verificationId = ''.obs;
  var isRegistrationSuccessful = false.obs;
  final CartController cartController = Get.find<CartController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController mobileNoController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController passwordConfirmController =
      TextEditingController();
  final TextEditingController otpController = TextEditingController();

  // List to keep track of registered mobile numbers
  final List<String> registeredMobileNumbers = [];

  void togglePasswordVisibility() {
    obsecure.value = !obsecure.value;
  }

  void toggleConfirmPasswordVisibility() {
    obsecureConfirm.value = !obsecureConfirm.value;
  }

  void toggleCheckbox(bool? value) {
    isChecked.value = value ?? false;
  }

  // Send OTP without registering the user
  Future<void> startOtpVerification() async {
    if (_validateForm()) {
      final phoneNumber = mobileNoController.text;
      if (registeredMobileNumbers.contains(phoneNumber)) {
        Get.snackbar('Error', 'This mobile number is already registered.',
            snackPosition: SnackPosition.BOTTOM);
        return; // Stop the registration process
      }
      isLoading.value = true;
      await sendOtp();
      showOtpField.value = true; // Show OTP field after sending OTP
      isLoading.value = false;
      GetStorage().write('status', '4');
      Get.to(() => OtpField());
    }
  }

  // Method to send OTP
  Future<void> sendOtp() async {
    final phoneNumber =
        '${selectedCountryCode.value}${mobileNoController.text}';
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          Get.snackbar('Success', 'Phone number verified!',
              snackPosition: SnackPosition.BOTTOM);
          await registerUser();
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar('Error', 'Failed to verify phone number: ${e.message}',
              snackPosition: SnackPosition.BOTTOM);
        },
        codeSent: (String verificationId, int? resendToken) {
          this.verificationId.value = verificationId;
          Get.snackbar(
              'OTP Sent', 'An OTP has been sent to your mobile number.',
              snackPosition: SnackPosition.BOTTOM);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          this.verificationId.value = verificationId;
        },
      );
    } catch (e) {
      // Get.snackbar('Error', 'An error occurred while sending OTP: $e',
      //     snackPosition: SnackPosition.BOTTOM);
      print('Errornum: $e');
    }
  }

  // Verify OTP and then register the user
  Future<void> verifyOtpAndRegister() async {
    final String otp = otpController.text.trim();
    if (otp.isEmpty) {
      Get.snackbar('Error', 'Please enter the OTP.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (verificationId.value.isEmpty) {
      Get.snackbar(
          'Error', 'Verification ID is missing. Please wait or resend OTP.',
          snackPosition: SnackPosition.BOTTOM);
      print('Error: verificationId is empty');
      return;
    }

    isLoading.value = true; // Start loading
    try {
      print('Verifying OTP: $otp with ID: ${verificationId.value}');
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otp,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      Get.snackbar('Success', 'Phone number verified successfully!',
          snackPosition: SnackPosition.BOTTOM);
      registerUser();
    } catch (e) {
      Get.snackbar('Error', 'Failed to verify OTP: $e',
          snackPosition: SnackPosition.BOTTOM);
      print('Error verifying OTP: $e');
    } finally {
      isLoading.value = false; // Stop loading
    }
  }

  Future<void> registerUser() async {
    isLoading.value = true;

    try {
      final String? selectedStoreId = GetStorage().read('selected_shop_id');
      final double? latitude = GetStorage().read('latitude');
      final double? longitude = GetStorage().read('longitude');
      final String? language =
          GetStorage().read('selectedLanguage') ?? 'English';
      String? fcmToken = GetStorage().read('fcm_token');
      if (fcmToken == null || fcmToken.isEmpty) {
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
          if (fcmToken != null) {
            GetStorage().write('fcm_token', fcmToken);
            print('Fetched new FCM Token: $fcmToken');
          }
        } catch (e) {
          print('Error fetching FCM token: $e');
        }
      }

      final response = await http.post(
        Uri.parse(Api.Register),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': nameController.text,
          'mobile_no': mobileNoController.text,
          'email': emailController.text,
          'password': passwordController.text,
          'password_confirmation': passwordConfirmController.text,
          'shop_id': selectedStoreId,
          'latitude': latitude,
          'longitude': longitude,
          'language': language,
          'fcm_token': fcmToken,
        }),
      );

      print("Response body: ${response.body}");

      final responseData = jsonDecode(response.body);
      // print(response.body);
      print(response.statusCode);
      if (response.statusCode == 201) {
        print(response.body);
        print(response.statusCode);
        isRegistrationSuccessful.value = true;

        final registerResponse = RegisterResponse.fromJson(responseData);
        String? accessToken = registerResponse.user?.accessToken;

        await GetStorage().write('access_token', accessToken);
        GetStorage().write('isSignUp', true);

        Get.snackbar('Success', 'Registration successful!',
            snackPosition: SnackPosition.BOTTOM);

        if (cartController.cartItems.isNotEmpty) {
          for (var cartItem in cartController.cartItems) {
            await cartController.postCartItems(cartItem);
          }
        }

        registeredMobileNumbers.add(mobileNoController.text);
        Get.offAll(() => CustomBottomNavBar());
      } else {
        // Handle and simplify duplicate email error
        final errorRaw = responseData['error'] ??
            responseData['message'] ??
            'Registration failed';
        String userFriendlyError = errorRaw.toString();

        // Clean duplicate entry errors
        if (userFriendlyError.contains("Duplicate entry")) {
          final match =
              RegExp(r"Duplicate entry '(.+?)'").firstMatch(userFriendlyError);
          if (match != null) {
            final email = match.group(1);
            userFriendlyError = "Email '$email' is already registered.";
          }
        }

        Get.snackbar(
          'Error',
          userFriendlyError,
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 4),
        );
      }
    } catch (e) {
      print('Errorsdsds: $e');
      Get.snackbar(
        'Error',
        'An error occurred. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Form validation logic
  bool _validateForm() {
    if (nameController.text.isEmpty ||
        //addressController.text.isEmpty ||
        mobileNoController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        passwordConfirmController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    if (passwordController.text.length < 8) {
      Get.snackbar('Error', 'Password must be at least 8 characters long',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    if (passwordController.text != passwordConfirmController.text) {
      Get.snackbar('Error', 'Passwords do not match',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    if (!isChecked.value) {
      Get.snackbar('Error', 'Please agree to the terms',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    return true;
  }

  Future<void> validateMobile() async {
    final String mobileNumber = mobileNoController.text;

    if (mobileNumber.isEmpty) {
      Get.snackbar('Error', 'Mobile number is required',
          snackPosition: SnackPosition.BOTTOM);
      isRegistrationSuccessful.value = false; // Set to false on error
      return;
    }

    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse('${Api.ApiUrl}/validate-mobile'),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'mobile_no': mobileNoController.text,
        }),
      );

      if (response.statusCode == 200) {
        // Parse the response if needed
        final responseData = jsonDecode(response.body);
        //Get.snackbar('Success', 'Mobile number validated successfully!',
        //snackPosition: SnackPosition.BOTTOM);
        print('Response: $responseData');

        isRegistrationSuccessful.value = true; // Set to true on success
      } else {
        Get.snackbar('Error', 'Validation failed: ${response.body}',
            snackPosition: SnackPosition.BOTTOM);
        isRegistrationSuccessful.value = false; // Set to false on failure
      }
    } catch (e) {
      // Get.snackbar('Error', 'An error occurred: $e',
      //     snackPosition: SnackPosition.BOTTOM);
      print('Error: $e');
      isRegistrationSuccessful.value = false; // Set to false on error
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    // addressController.dispose();
    mobileNoController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    otpController.dispose();
    super.onClose();
  }
}
