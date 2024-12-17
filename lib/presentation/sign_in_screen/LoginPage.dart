import 'package:fishing_tackles/presentation/CheckOut/CheckOut.dart';
import 'package:fishing_tackles/presentation/sign_up_screen/SignUpPage.dart';
import 'package:fishing_tackles/widgets/Button.dart';
import 'package:fishing_tackles/widgets/CustomTextField.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class Loginpage extends StatelessWidget {
  const Loginpage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
                child: Text(
              'Login',
              style: TextStyle(fontSize: 30.sp, fontWeight: FontWeight.w700),
            )),
            Text('Please Register using account detail bellow.'),
            SizedBox(
              height: 20.h,
            ),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Email/Mobile No',
            ),
            SizedBox(
              height: 20.h,
            ),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Password',
            ),
            SizedBox(
              height: 40.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [Text('Forgot Password?')],
            ),
            SizedBox(
              height: 20.h,
            ),
            Button(
              color: Colors.black,
              size: Size(200.w, 40.h),
              text: Text(
                'LOGIN',
                style: TextStyle(color: Colors.white),
              ),
              ontap: () {
                Get.offAll(Checkout());
              },
            ),
            SizedBox(
              height: 14.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account?"),
                GestureDetector(
                  onTap: () {
                    Get.to(Signuppage());
                  },
                    child: Text(
                  'Create here',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ))
              ],
            )
          ],
        ),
      ),
    );
  }
}
