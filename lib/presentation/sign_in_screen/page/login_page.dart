import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:armaan_mini_market/presentation/Skip/Skip.dart';
import '../../../widgets/button/button.dart';
import '../../../widgets/textfield/custom_textfield.dart';
import '../../Forgot_password_otp.dart';
import '../../Language Selection/language_controller.dart';
import '../../sign_up_screen/controller/location_controller.dart';
import '../../sign_up_screen/controller/signup_controller.dart';
import '../../sign_up_screen/page/signup_page.dart';
import '../controller/login_controller.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController loginController = Get.put(LoginController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    final LocationController locationController = Get.put(LocationController());
    final SignupController signupController = Get.put(SignupController());
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 100.h),
                Text(
                  languagecontroller.LoginText,
                  style: TextStyle(
                      fontSize: ScreenUtil().screenWidth > 600 ? 20.sp : 30.sp,
                      fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8.h),
                Text(
                  languagecontroller.logyouraccountText,
                  style:
                      TextStyle(color: Colors.grey.shade600, fontSize: 14.sp),
                ),
                SizedBox(height: 40.h),
                Text(
                  languagecontroller.phonenoText,
                  style:
                      TextStyle(fontWeight: FontWeight.w800, fontSize: 16.sp),
                ),
                SizedBox(height: 8.h),
                CustomTextfield(
                  keytype: TextInputType.number,
                  controller: loginController.numberController,
                  isValid: loginController.isNumberValid.value,
                  obsecuretext: false,
                  onchange: (value) {
                    loginController.validateEmail(value);
                  },
                  validator: (value) => loginController.validateEmail(value!),
                  on_saveds: (value) {
                    loginController.numberController.text = value!;
                  },
                  fillclr: Colors.grey.shade200,
                  bdrds: 10.r,
                  preffix: const Icon(Icons.phone, color: AppColors.primary),
                  hint: languagecontroller.enternoText,
                ),
                SizedBox(height: 20.h),
                Text(
                  languagecontroller.passwordText,
                  style:
                      TextStyle(fontWeight: FontWeight.w800, fontSize: 16.sp),
                ),
                SizedBox(height: 8.h),
                Obx(
                  () => CustomTextfield(
                    controller: loginController.passwordController,
                    valid: AutovalidateMode.onUserInteraction,
                    validator: (value) =>
                        loginController.validatePassword(value!),
                    onchange: (value) {
                      loginController.validatePassword(value);
                    },
                    isValid: loginController.isPasswordValid.value,
                    obsecuretext: loginController.obsecure.value,
                    fillclr: Colors.grey.shade200,
                    bdrds: 10.r,
                    preffix:
                        const Icon(Icons.lock_outlined, color: AppColors.primary),
                    hint: languagecontroller.enterpassText,
                    suffix: GestureDetector(
                      onTap: () {
                        loginController.obsecure.value =
                            !loginController.obsecure.value;
                      },
                      child: Icon(
                        loginController.obsecure.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Get.to(const ForgotPasswordOtp());
                    },
                    child: Text(
                      languagecontroller.forgotpassText,
                      style: TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14.sp),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Button(
                  color: AppColors.primary,
                  size: Size(340.w, 45.h),
                  text: Text(
                    languagecontroller.LoginText,
                    style: TextStyle(fontSize: 18.sp, color: Colors.white),
                  ),
                  ontap: () {
                    if (loginController.validateEmail(
                                loginController.numberController.text) ==
                            null &&
                        loginController.validatePassword(
                                loginController.passwordController.text) ==
                            null) {
                      loginController.login();
                    } else {
                      Get.snackbar('Error', 'Please enter valid credentials');
                    }
                  },
                ),
                SizedBox(
                  height: 10.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      languagecontroller.dontaccText,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    GestureDetector(
                      onTap: () async {
                        bool permissionGranted =
                            await locationController.getLocation();
                        if (permissionGranted) {
                          print(
                              'Location: ${locationController.location.value}');
                          Get.to(const SignupPage());
                        } else {
                          Get.snackbar(
                            'Permission Required',
                            locationController.location.value,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
                      child: Text(
                        languagecontroller.createhereText,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Get.to(SkipPage());
                    },
                    child: Text(
                      languagecontroller.skipinText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        decoration: TextDecoration.underline,
                        decorationThickness: 1.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
