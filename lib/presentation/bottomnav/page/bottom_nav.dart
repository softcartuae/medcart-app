import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/account/notification/notification.dart';
import '../../../Promotion_Single/Promotion_Single.dart';
import '../../Cart/cart_controller.dart';
import '../../Cart/cart_page.dart';
import '../../Language Selection/language_controller.dart';
import '../../Promotions/promotions_page.dart';
import '../../Categories/categories_navbar.dart';
import '../../WishList/WishListPage.dart';
import '../../WishList/WishList_Controller.dart';
import '../../account/account.dart';
import '../../account/notification/notification_controller.dart';
import '../../delas.dart';
import '../../home_screen/controller/home_controller.dart';
import '../../home_screen/page/home_page.dart';
import '../controller/bottomnav_controller.dart';

class CustomBottomNavBar extends StatelessWidget {
  final List<Widget> pages = [
    HomePage(),
    CategoriesNavbar(),
    DealsPage(),
    // Instead of directly using WishlistPage(), use a builder with binding
    GetBuilder<WishlistController>(
      init: WishlistController(),
      builder: (_) => WishlistPage(),
    ),
    CartPage(),
    NotificationPage(),
  ];

  final List<GlobalKey<NavigatorState>> navigatorKeys = List.generate(
    6,
    (index) => GlobalKey<NavigatorState>(),
  );

  @override
  Widget build(BuildContext context) {
    final BottomNavController bottomNavController =
        Get.put(BottomNavController());
    final CartController cartController = Get.put(CartController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    final HomeController homeController = Get.put(HomeController());
    final NotificationController notificationController =
        Get.put(NotificationController()); // Use the existing controller

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        body: Obx(
          () {
            return WillPopScope(
              onWillPop: () async {
                final NavigatorState? currentNavigator =
                    navigatorKeys[bottomNavController.selectedIndex.value]
                        .currentState;
                if (currentNavigator != null && currentNavigator.canPop()) {
                  currentNavigator.pop();
                  return false; // Prevent the app from closing
                } else if (bottomNavController.selectedIndex.value != 0) {
                  bottomNavController.updateIndex(0);
                  return false; // Go to Home tab
                } else {
                  return true; // Allow the app to close if there's nothing to pop
                }
              },
              child: Navigator(
                key: navigatorKeys[bottomNavController.selectedIndex.value],
                onGenerateRoute: (settings) {
                  return MaterialPageRoute(
                    builder: (_) =>
                        pages[bottomNavController.selectedIndex.value],
                  );
                },
              ),
            );
          },
        ),
        bottomNavigationBar: Obx(
          () {
            final cartItemCount = cartController.isLoggedIn()
                ? int.tryParse(cartController.total_quantity.value) ?? 0
                : cartController.localCartItemCount;
            final unreadCount = notificationController.unreadCount.value;
            return BottomNavigationBar(
              currentIndex: bottomNavController.selectedIndex.value,
              onTap: (index) {
                if (index == 0) {
                  navigatorKeys[0]
                      .currentState
                      ?.popUntil((route) => route.isFirst);
                  bottomNavController.updateIndex(index);
                  // homeController.fetchCategories();
                  //   GetStorage().write('selectedButton', 'grocery');
                  //   print('Selected Button: Grocery');
                } else if (index == 3) {
                  // Wishlist index
                  // Force recreation of the wishlist page and controller
                  navigatorKeys[3] = GlobalKey<NavigatorState>();
                  Get.delete<
                      WishlistController>(); // Remove existing controller
                  Get.put(WishlistController()); // Create new controller
                }
                bottomNavController.updateIndex(index);
              },
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: _buildIcon('assets/home.svg', 0, bottomNavController),
                  label: languagecontroller.homeText,
                ),
                BottomNavigationBarItem(
                  icon: _buildIcon(
                      'assets/categories.svg', 1, bottomNavController),
                  label: languagecontroller.categoriesText,
                ),
                BottomNavigationBarItem(
                  icon: _buildIcon('assets/offer.svg', 2, bottomNavController),
                  label: languagecontroller.dealsText,
                ),
                BottomNavigationBarItem(
                  icon: _buildIcon('assets/fav.svg', 3, bottomNavController),
                  label: "Favorite",
                ),
                BottomNavigationBarItem(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _buildIcon('assets/cart3.svg', 4, bottomNavController),
                      if (cartItemCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.yellow.shade800,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2.w,
                              ),
                            ),
                            constraints: BoxConstraints(
                              minWidth: 18.w,
                              minHeight: 18.h,
                            ),
                            child: Center(
                              child: Text(
                                '$cartItemCount',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.h,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: languagecontroller.cartText,
                ),
                // BottomNavigationBarItem(
                //   icon: Stack(
                //     clipBehavior: Clip.none,
                //     children: [
                //       _buildIcon('assets/notification.svg', 5, bottomNavController),
                //       if (unreadCount > 0)
                //         Positioned(
                //           right: -4,
                //           top: -4,
                //           child: Container(
                //             padding: EdgeInsets.all(6),
                //             decoration: BoxDecoration(
                //               shape: BoxShape.circle,
                //               color: Colors.yellow.shade800,
                //               border: Border.all(
                //                 color: AppColors.primary,
                //                 width: 2.w,
                //               ),
                //             ),
                //             constraints: BoxConstraints(
                //               minWidth: 18.w,
                //               minHeight: 18.h,
                //             ),
                //             child: Center(
                //               child: Text(
                //                 '$unreadCount',
                //                 style: TextStyle(
                //                   color: AppColors.primary,
                //                   fontWeight: FontWeight.bold,
                //                   fontSize: 10.h,
                //                 ),
                //               ),
                //             ),
                //           ),
                //         ),
                //     ],
                //   ),
                //   label: languagecontroller.notificationText,
                // ),
              ],
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.black,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedFontSize: 8.sp,
              unselectedFontSize: 8.sp,
              selectedLabelStyle: TextStyle(
                  fontSize: 8.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0),
              unselectedLabelStyle: TextStyle(
                fontSize: 8.sp,
                letterSpacing: 0, // Adds slight spacing for unselected labels
              ),
              elevation: 0,
            );
          },
        ),
      ),
    );
  }

  Widget _buildIcon(
      String imagePath, int index, BottomNavController controller) {
    bool isSelected = controller.selectedIndex.value == index;
    return Container(
      height: index == 3 ? 40.h : 34.h,
      width: index == 3 ? 50.w : 40.w,
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: SvgPicture.asset(
          imagePath,
          width: index == 3 ? 25.w : 18.w,
          height: index == 3 ? 25.h : 18.h,
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}
