import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../presentation/Language Selection/language_controller.dart';


class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double toolbarHeight;

  const CustomAppBar({
    super.key,
    this.toolbarHeight = 80,
  });

  @override
  Widget build(BuildContext context) {
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    

    return AppBar(
      toolbarHeight: toolbarHeight,
      backgroundColor: AppColors.primary,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        languagecontroller.homeText,
        style: TextStyle(
            fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);
}
