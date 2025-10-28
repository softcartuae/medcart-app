import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:armaan_mini_market/presentation/account/change_email/change_email_controller.dart';
import 'package:armaan_mini_market/widgets/button/button.dart';

import '../../../widgets/textfield/custom_textfield.dart';
import '../../Language Selection/language_controller.dart';

class ChangeEmailPage extends StatelessWidget {
  final ChangeEmailController controller = Get.put(ChangeEmailController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());
  @override
  Widget build(BuildContext context) {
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
            languagecontroller.emailText,
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.grey[100],
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                languagecontroller.youremailText,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 16.h),
              CustomTextfield(
                bdrds: 10.r,
                fillclr: Colors.grey.shade200,
                hint: "Email",
                controller: controller.emailController,
                preffix: Icon(Icons.mail, color: AppColors.primary),
              ),
              SizedBox(height: 24.h),
              Obx(() => controller.isLoading.value
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 40.h,
                      child: Button(
                        color: AppColors.primary,
                        text: Text(
                          languagecontroller.submitText,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ontap: () {
                          if (controller.emailController.text.isNotEmpty) {
                            controller.postEmail();
                          } else {
                            // Get.snackbar(
                            //   'Error',
                            //   'Please enter an address',
                            //   snackPosition: SnackPosition.BOTTOM,
                            //   backgroundColor: AppColors.primary[400],
                            //   colorText: Colors.white,
                            // );
                          }
                        },
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
