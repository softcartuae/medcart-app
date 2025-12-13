import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/data/models/register_model.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_controller.dart';
import 'package:armaan_mini_market/presentation/Language Selection/language_controller.dart';
import 'package:armaan_mini_market/presentation/WishList/WishListPage.dart';
import 'package:armaan_mini_market/presentation/account/account.dart';
import 'package:armaan_mini_market/presentation/account/language.dart';
import 'package:armaan_mini_market/presentation/account/notification/notification.dart';
import 'package:armaan_mini_market/presentation/account/notification/notification_controller.dart';
import 'package:armaan_mini_market/presentation/account/user_data.dart';
import 'package:armaan_mini_market/presentation/bottomnav/page/bottom_nav.dart';
import 'package:armaan_mini_market/presentation/favorite/fav_page.dart';
import 'package:armaan_mini_market/presentation/home_screen/controller/home_controller.dart';
import 'package:armaan_mini_market/presentation/sign_in_screen/page/login_page.dart';
import 'package:armaan_mini_market/presentation/sign_up_screen/page/signup_page.dart';
import 'package:http/http.dart' as http;

import '../../presentation/Rewards/RewardsPage.dart';
import '../../presentation/WishList/WishList_Binding.dart';

class CustomMenu extends StatelessWidget {
  final HomeController controller;

  CustomMenu({Key? key, required this.controller}) : super(key: key);

  final CartController cartController = Get.put(CartController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());
  final NotificationController notificationController =
      Get.put(NotificationController());
  final HomeController homeController = Get.put(HomeController());
  final box = GetStorage();
  final List<IconData> accounticon = [
    Icons.home,
    Icons.person,
    Icons.language_outlined,
    Icons.notifications_outlined,
    Icons.info_outline,
    Icons.favorite_border,
    Icons.card_giftcard_sharp,
    Icons.campaign,
    Icons.share,
    Icons.assignment_return,
    Icons.logout,
  ];

  final List<String> accountTextKeys = [
    'home',
    'account',
    'language',
    'notification',
    'shop_info',
    'Favorite',
    'Rewards',
    'offers',
    'Share app',
    'return_policies',
    'logout',
  ];

  Future<void> logout() async {
    final box = GetStorage();
    final token = box.read('access_token');
    final response = await http.post(
      Uri.parse(Api.Logout),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      box.remove('access_token');
      Get.snackbar('Logout', 'Successfully logged out',
          snackPosition: SnackPosition.BOTTOM);
      cartController.clearLocalCart();
      Get.offAll(CustomBottomNavBar());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fetch notifications when the menu is built
    notificationController.fetchNotifications();

    final box = GetStorage();
    final token = box.read('access_token');
    final UserController userController = Get.put(UserController());

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      transform: Matrix4.translationValues(
        controller.isMenuOpen.value ? 0 : -300.w,
        0,
        0,
      ),
      width: 280.w,
      color: Colors.white,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              height: 110.h,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.primary,
              ),
              child: Stack(
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                    child: token != null
                        ? FutureBuilder<UserModel?>(
                            future: userController.fetchUserData(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              } else if (snapshot.hasData) {
                                final user = snapshot.data;
                                return Row(
                                  children: [
                                    Container(
                                      height: 84.h,
                                      width: 90.w,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(18.r),
                                        color: Colors.white,
                                      ),
                                      child: CircleAvatar(
                                        backgroundColor: Colors.transparent,
                                        child: ClipOval(
                                          child: user?.image == null ||
                                                  user!.image!.isEmpty
                                              ? Icon(Icons.person, size: 60.h)
                                              : CustomNetworkImage(
                                                  imageUrl:
                                                      '${Api.ImageUrl}/users/${user.image}',
                                                  height: 60.h,
                                                  width: 70.w,
                                                  fit: BoxFit.fill,
                                                  errorWidget: Icon(
                                                      Icons.person,
                                                      size: 60.h),
                                                ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          user?.name ?? 'NAME',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          user?.email ?? 'Email',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              } else {
                                return const Center(
                                    child: Text('No user data found.',
                                        style: TextStyle(color: Colors.white)));
                              }
                            },
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed: () => Get.to(const LoginPage()),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.w, vertical: 10.h),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8.r)),
                                    ),
                                    child: const Text("Login",
                                        style: TextStyle(color: Colors.black)),
                                  ),
                                  SizedBox(width: 10.w),
                                  TextButton(
                                    onPressed: () => Get.to(const SignupPage()),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 20.w, vertical: 10.h),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8.r)),
                                    ),
                                    child: const Text("Sign Up",
                                        style: TextStyle(color: Colors.black)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  Positioned(
                    top: 0.h,
                    right: 0.w,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios_rounded,
                          color: Colors.white, size: 24.sp),
                      onPressed: () {
                        controller.toggleMenu(); // Close the menu
                      },
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: accounticon.length,
                itemBuilder: (context, index) {
                  final accountText = accountTextKeys[index].tr;

                  // Skip logout if not logged in
                  if (accountText == 'logout'.tr &&
                      GetStorage().read('access_token') == null) {
                    return const SizedBox.shrink();
                  }
                  // Skip Rewards if not logged in
                  if (accountText == 'Rewards'.tr &&
                      GetStorage().read('access_token') == null) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 34.w,
                          height: 30.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Icon(accounticon[index]),
                        ),
                        title: accountText == 'notification'.tr
                            ? Row(
                                children: [
                                  Text("notification".tr),
                                  SizedBox(width: 8.w),
                                  Obx(() {
                                    if (notificationController.count.value >
                                            0 &&
                                        GetStorage().read('access_token') !=
                                            null) {
                                      return Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w, vertical: 4.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Text(
                                          notificationController.count.value
                                              .toString(),
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  }),
                                ],
                              )
                            : Text(accountText),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded),
                        onTap: () {
                          if (accountText == 'logout'.tr) {
                            Get.dialog(
                              AlertDialog(
                                title: Text('logout'.tr),
                                content: const Text(
                                    'Are you sure you want to logout?'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Get.back(),
                                      child: const Text('No')),
                                  TextButton(
                                      onPressed: () {
                                        Get.back();
                                        logout();
                                      },
                                      child: const Text('Yes')),
                                ],
                              ),
                            );
                          } else {
                            _handleNavigation(accountText);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            GestureDetector(
              onTap: () async {
                // Show confirmation dialog
                bool confirmDelete = await showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: const Text(
                          'Are you sure you want to delete your account? This action cannot be undone and also all your datas will be lost.'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Delete',
                              style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    );
                  },
                );

                if (confirmDelete != true) return;

                try {
                  final mobile = box.read(
                      'mobile_no'); // Get mobile from Hive/SharedPreferences
                  final response = await http.get(
                    Uri.parse('${Api.BaseUrl}/delete/user/$mobile'),
                  );

                  debugPrint('Status Code: ${response.statusCode}');
                  debugPrint('Response Body: ${response.body}');
                  print(response.request);
                  if (response.statusCode == 200) {
                    print(response.request);
                    print(response.body);
                    Get.offAll(() => CustomBottomNavBar());

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Account deleted successfully')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Failed to delete account: ${response.body}')),
                    );
                  }
                } catch (e) {
                  debugPrint('Delete Account Error: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Error occurred while deleting account')),
                  );
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Row(
                  children: [
                    const Icon(Icons.delete, color: AppColors.primary),
                    SizedBox(width: 8.w),
                    Text('Delete Account',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10.h),
            const Center(child: Text("Find Us On")),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    print("Tapped");
                    languagecontroller.openWhatsApp();
                  },
                  child: CustomNetworkImage(
                    imageUrl:
                        "https://static.vecteezy.com/system/resources/thumbnails/018/930/746/small/whatsapp-logo-whatsapp-icon-whatsapp-transparent-free-png.png",
                    width: 38.w,
                  ),
                ),
                CustomNetworkImage(
                  imageUrl:
                      "https://cdn-icons-png.flaticon.com/128/15707/15707749.png",
                  width: 24.w,
                ),
                SizedBox(
                  width: 6.w,
                ),
                CustomNetworkImage(
                  imageUrl:
                      "https://cdn-icons-png.flaticon.com/128/5968/5968764.png",
                  width: 24.w,
                ),
              ],
            ),

            SizedBox(
                height: 20
                    .h), // Add spacing at the bottom to ensure smooth scrolling
          ],
        ),
      ),
    );
  }

  void _handleNavigation(String accountText) {
    if (accountText == 'home'.tr) {
      controller.toggleMenu();
    } else if (accountText == 'notification'.tr) {
      Get.to(NotificationPage());
    } else if (accountText == 'language'.tr) {
      Get.to(LanguagePage());
    } else if (accountText == 'account'.tr) {
      Get.to(Account());
    } else if (accountText == 'shop info'.tr) {
      // Handle shop info
    } else if (accountText == 'Favorite'.tr) {
      Get.to(
        () => WishlistPage(),
        binding: WishlistBinding(),
      );
    } else if (accountText == 'Share app'.tr) {
      // Handle share app
    } else if (accountText == 'Rewards'.tr) {
      // Handle rewards navigation
      if (GetStorage().read('access_token') != null) {
        Get.to(const RewardsPage()); // Replace with your actual rewards page
      }
    } else if (accountText == 'offers'.tr) {
      if (controller.isMenuOpen.value) {
        controller.toggleMenu();
      }
      homeController.selectedIndex.value = 6;
      homeController.fetchPromotions();
      box.write('selectedButton', 'promotion');
    } else if (accountText == 'return_policies'.tr) {
      // Handle return policies
    }
  }
}
