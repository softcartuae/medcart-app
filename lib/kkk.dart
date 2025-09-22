// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
// import '../../Cart/cart_controller.dart';
// import '../../Cart/cart_page.dart';
// import '../../Language Selection/language_controller.dart';
// import '../../Promotions/promotions_page.dart';
// import '../../Categories/categories_navbar.dart';
// import '../../account/account.dart';
// import '../../account/notification/notification.dart';
// import '../../delas.dart';
// import '../../home_screen/controller/home_controller.dart';
// import '../../home_screen/page/home_page.dart';
// import '../controller/bottomnav_controller.dart';
//
// class CustomBottomNavBar extends StatelessWidget {
//   final List<Widget> pages = [
//     HomePage(),
//     CategoriesNavbar(),
//     DealsPage(),
//     Account(),
//     CartPage(), // Ensures CartPage rebuilds dynamically
//     NotificationPage(),
//   ];
//   final List<GlobalKey<NavigatorState>> navigatorKeys = List.generate(
//     6,
//         (index) => GlobalKey<NavigatorState>(),
//   );
//   @override
//   Widget build(BuildContext context) {
//     final BottomNavController bottomNavController = Get.put(BottomNavController());
//     final CartController cartController = Get.put(CartController());
//     final WelcomeController languageController = Get.put(WelcomeController());
//     final HomeController homeController = Get.put(HomeController());
//     final PersistentTabController persistentTabController = PersistentTabController(initialIndex: 0);
//
//     return Directionality(
//       textDirection: TextDirection.ltr,
//       child:Obx(
//             () {
//               Navigator(
//                 key: navigatorKeys[bottomNavController.selectedIndex.value],
//                 onGenerateRoute: (settings) {
//                   // Return the corresponding page based on selected tab index
//                   return MaterialPageRoute(
//                     builder: (_) => pages[bottomNavController.selectedIndex.value],
//                   );
//                 },
//               );
//           return PersistentTabView(
//             context,
//             controller: persistentTabController,
//             screens: pages,
//             items: [
//               PersistentBottomNavBarItem(
//                 icon: _buildIcon('assets/home.svg', 0, bottomNavController),
//                 title: languageController.homeText,
//               ),
//               PersistentBottomNavBarItem(
//                 icon: _buildIcon('assets/categories.svg', 1, bottomNavController),
//                 title: languageController.categoriesText,
//               ),
//               PersistentBottomNavBarItem(
//                 icon: _buildIcon('assets/offer.svg', 2, bottomNavController),
//                 title: languageController.dealsText,
//               ),
//               PersistentBottomNavBarItem(
//                 icon: _buildIcon('assets/account.svg', 3, bottomNavController),
//                 title: languageController.accountText,
//               ),
//               PersistentBottomNavBarItem(
//                 icon: Obx(() {
//                   final cartItemCount = cartController.isLoggedIn()
//                       ? int.tryParse(cartController.total_quantity.value) ?? 0
//                       : cartController.localCartItemCount;
//
//                   return Stack(
//                     clipBehavior: Clip.none,
//                     children: [
//                       _buildIcon('assets/cart3.svg', 4, bottomNavController),
//                       if (cartItemCount > 0)
//                         Positioned(
//                           right: -4,
//                           top: -4,
//                           child: Container(
//                             padding: EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: Colors.yellow.shade800,
//                               border: Border.all(
//                                 color: Color(0xFFEB1C23),
//                                 width: 2.w,
//                               ),
//                             ),
//                             constraints: BoxConstraints(
//                               minWidth: 18.w,
//                               minHeight: 18.h,
//                             ),
//                             child: Center(
//                               child: Text(
//                                 '$cartItemCount',
//                                 style: TextStyle(
//                                   color: Color(0xFFEB1C23),
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 10.h,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   );
//                 }),
//                 title: languageController.cartText,
//               ),
//               PersistentBottomNavBarItem(
//                 icon: _buildIcon('assets/notification.svg', 5, bottomNavController),
//                 title: languageController.notificationText,
//               ),
//             ],
//             onItemSelected: (index) {
//               bottomNavController.updateIndex(index);
//               if (index == 0) {
//                 homeController.fetchCategories();
//                 GetStorage().write('selectedButton', 'grocery');
//                 print('Selected Button: Grocery');
//               }
//             },
//             navBarHeight: 60.h,
//             navBarStyle: NavBarStyle.style2,
//             padding: EdgeInsets.symmetric(horizontal: 10.w),
//             decoration: NavBarDecoration(
//               colorBehindNavBar: Colors.transparent,
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildIcon(String imagePath, int index, BottomNavController controller) {
//     bool isSelected = controller.selectedIndex.value == index;
//     return Container(
//       height: 34.h,
//       width: 40.w,
//       padding: EdgeInsets.all(8.0),
//       decoration: BoxDecoration(
//         color: isSelected ? Color(0xFFEB1C23) : Colors.transparent,
//         borderRadius: BorderRadius.circular(20.r),
//       ),
//       child: Center(
//         child: SvgPicture.asset(
//           imagePath,
//           width: 20.w,
//           height: 20.h,
//           color: isSelected ? Colors.white : Colors.black,
//         ),
//       ),
//     );
//   }
// }
//
//
