import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../widgets/button/button.dart';
import '../widgets/textfield/custom_textfield.dart';
import 'Language Selection/language_controller.dart';
import 'forgot_password_otp_controller.dart'; // Corrected import for the controller

class ForgotPasswordOtp extends StatelessWidget {
  const ForgotPasswordOtp({super.key});

  @override
  Widget build(BuildContext context) {
    final ForgotPasswordOtpController forgotController =
        Get.put(ForgotPasswordOtpController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: Container(
                height: 22.h,
                width: 26.w,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.r)),
                child: Center(
                    child: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: AppColors.primary,
                  size: 20.sp,
                ))),
            onPressed: () {
              Get.back();
            },
          ),
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: AppColors.primary,
          title: Text(
            languagecontroller.forgotpasswordText,
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                languagecontroller.yournumberText,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Text(
                languagecontroller.sendanotpText,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 10.h),
              IntlPhoneField(
                controller: forgotController.mobileNoController,
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
                  fillColor: Colors.grey.shade200,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide.none,
                  ),
                ),
                initialCountryCode: 'IN',
                onChanged: (phone) {
                  forgotController.selectedCountryCode.value =
                      phone.countryCode;
                },
              ),
              // CustomTextfield(
              //   controller: forgotController.mobileNoController,
              //   fillclr: Colors.grey.shade200,
              //   bdrds: 10.r,
              //   preffix: Padding(
              //     padding: const EdgeInsets.all(8.0),
              //     child: Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         //Image.asset('assets/uae.png',width: 20.w,),
              //         Icon(Icons.phone, color: AppColors.primary),
              //         Text(
              //           '+971 ',  // Static UAE country code
              //           style: TextStyle(color: Colors.black),
              //         ),
              //       ],
              //     ),
              //   ),
              //   // hint: 'Enter your phone number',
              //   keytype: TextInputType.phone,
              //   onchange: (value) {
              //     forgotController.selectedCountryCode.value = '+971'; // Store the UAE country code
              //   },
              // ),
              SizedBox(height: 20.h),
              // Send OTP Button
              SizedBox(
                width: double.infinity,
                child: Button(
                  size: Size(double.infinity, 40.h),
                  text: Text(languagecontroller.sendotpText,
                      style: TextStyle(color: Colors.white, fontSize: 16.sp)),
                  color: AppColors.primary,
                  ontap: forgotController.isLoading.value
                      ? null
                      : () async {
                          // Print message for debugging
                          print(
                              "Register button clicked, validating mobile number.");

                          // Validate the mobile number
                          await forgotController.validateMobile();

                          // Check if validation succeeded
                          if (forgotController.isOtpVisible.value) {
                            print(
                                "Mobile number validated. Proceeding to OTP verification.");
                            forgotController.startOtpVerification();
                          } else {
                            print(
                                "Mobile number validation failed. Staying on the current page.");
                          }
                        },
                ),
              ),
              SizedBox(height: 20.h),

              // Show OTP field and verify button if OTP is sent
              Obx(() {
                if (forgotController.isOtpVisible.value) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // OTP input field
                      Text(
                        languagecontroller.enterOTPsentText,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextField(
                        controller: forgotController.otpController,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 15.h),
                          fillColor: Colors.grey.shade200,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 20.h),

                      // Verify OTP Button
                      SizedBox(
                        width: double.infinity,
                        child: Button(
                          size: Size(double.infinity, 40.h),
                          text: Text(languagecontroller.verifyotpText,
                              style: TextStyle(
                                  color: Colors.white, fontSize: 16.sp)),
                          color: AppColors.primary,
                          ontap: () {
                            forgotController.verifyOtpAndResetPassword();
                          },
                        ),
                      ),
                    ],
                  );
                }
                return Container(); // Return an empty container when OTP is not visible
              }),
            ],
          ),
        ),
      ),
    );
  }
}
