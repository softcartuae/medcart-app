import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../widgets/Button.dart';
import '../../widgets/CustomTextField.dart';

class Signuppage extends StatelessWidget {
  const Signuppage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding:  EdgeInsets.symmetric(vertical: 40.h,horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(child: Text('Creat a new account',style: TextStyle(fontSize: 30.sp,fontWeight: FontWeight.w700),)),
            Text('Please Register using account detail bellow.'),
            SizedBox(height: 20.h,),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Username',
            ),
            SizedBox(height: 20.h,),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Password',
            ),
            SizedBox(height: 20.h,),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Mobile No',
            ),
            SizedBox(height: 20.h,),
            CustomTextfield(
              bdrds: 14.r,
              fillclr: Colors.grey.shade200,
              hint: 'Email',
            ),
            SizedBox(height: 28.h,),
            Button(
              color: Colors.black,
              size: Size(200.w, 40.h),
              text: Text('REGISTER',style: TextStyle(color: Colors.white),),
              ontap: () {

              },)
          ],
        ),
      ),
    );
  }
}
