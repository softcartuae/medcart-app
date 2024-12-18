import 'dart:convert';
<<<<<<< HEAD
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fishing_tackles/presentation/ProductView/ProductView.dart';
import 'package:fishing_tackles/presentation/home_screen/model/Home_Model.dart';
import 'package:fishing_tackles/widgets/app_bar/Appbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get_storage/get_storage.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart'as http;

class ApiService {
  final String baseUrl = 'https://tackletips.in/api/index';
 final box = GetStorage();
  Future<ApiResponse?> fetchApiResponse() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ApiResponse.fromJson(data['data']);
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in fetchApiResponse: $e");
      return null;
    }
  }
}


class ViewPageController extends GetxController {
  var isLoading = true.obs;
  var apiResponse = Rx<ApiResponse?>(null);
  var activeIndex = 0.obs;

  final ApiService _apiService = ApiService();

  Future<void> fetchApiResponse() async {
    try {
      isLoading.value = true;
      final result = await _apiService.fetchApiResponse();
      if (result != null) {
        apiResponse.value = result;
      } else {
        throw Exception("No data received from the API");
      }
    } catch (e) {
      print("Error in fetchApiResponse: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void setActiveIndex(int index) {
    activeIndex.value = index;
  }
}


=======
import 'package:fishing_tackles/presentation/home_screen/model/Home_Model.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0

class ViewPage extends StatelessWidget {
  ViewPage({Key? key}) : super(key: key);

<<<<<<< HEAD
  @override
  Widget build(BuildContext context) {
    // Get the controller instance
    final controller = Get.put(ViewPageController());

    // Fetch the data when the page is initialized
    controller.fetchApiResponse();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: 'Home',
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (controller.apiResponse.value == null) {
          return const Center(child: Text('No data available'));
        } else {
          final data = controller.apiResponse.value!;
          // Create a list of widgets to be dynamically rendered
          final sections = [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(color: Colors.black),
                        suffixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    height: 40.h,
                    width: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(Icons.filter_alt, color: Colors.white),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            _buildCarousel(data.slider),
            SizedBox(height: 13.h),
            Brandd(data.brands),
            SizedBox(height: 13.h),
            categoryy(data.category),
            SizedBox(height: 13.h),
            _buildSection('Products', data.seasonalProduct,"https://tackletips.in/uploads/product/"),
            SizedBox(height: 13.h),
            _buildSection('Offers', data.offer,"https://tackletips.in/uploads/offer/"),
            SizedBox(height: 13.h),
            _buildSection('NewProducts', data.newProducts,""),
            SizedBox(height: 13.h),
            _buildSection('NewReal', data.newReal,""),
            SizedBox(height: 13.h),
            _buildSection('NewRod', data.newRod,""),
            SizedBox(height: 13.h),
            _buildSection('NewLine', data.newLine,""),
            SizedBox(height: 13.h),
            _buildSection('NewLure', data.newLure,""),
            SizedBox(height: 13.h),
            _buildSection('NewAccessories', data.newAccessories,""),
            SizedBox(height: 13.h),
            _buildSection('NewTerminal', data.newTerminal,""),
            SizedBox(height: 13.h),
            _buildSection('NewApparel', data.newApparel,""),
            SizedBox(height: 13.h),
            _buildSection('NewSpare', data.newSpare,""),
            SizedBox(height: 13.h),
            _buildSection('Featured', data.featured,""),
            SizedBox(height: 13.h),
            Brandd(data.featBrands),
          ];

          return ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: sections.length,
            itemBuilder: (context, index) {
              return sections[index];
            },
          );
        }
      }),
    );
  }

  Widget _buildCarousel(List<Sliderss> sliders) {
    final controller = Get.put(ViewPageController());
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 150.h,
            enlargeCenterPage: true,
            aspectRatio: 16 / 9,
            viewportFraction: 0.9,
            onPageChanged: (index, reason) {
              controller.setActiveIndex(index);
            },
          ),
          items: sliders.map((slider) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(
                          "https://tackletips.in/uploads/home-slider/${slider.imgName}"),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        SizedBox(height: 8), // Add some space between carousel and indicator
        Obx(() {
          return AnimatedSmoothIndicator(
            activeIndex: controller.activeIndex.value, // Use the reactive variable for the active index
            count: sliders.length, // The number of images in the carousel
            effect: ExpandingDotsEffect(
              activeDotColor: Colors.black,
              dotColor: Colors.grey.shade300,
              dotHeight: 8.0,
              dotWidth: 8.0,
              expansionFactor: 3.0,
            ),
          );
        }),
      ],
    );
  }

  // Section Builder
  Widget _buildSection(String title, List<Product> products, String ImageUrl) {
=======
  Future<ApiResponse> fetchApiResponse() async {
    const String url = 'https://tackletips.in/api/index';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return ApiResponse.fromJson(data['data']);
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Data'),
      ),
      body: FutureBuilder<ApiResponse>(
        future: fetchApiResponse(), // Call the fetch function here
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data available'));
          } else {
            final data = snapshot.data!;
            return ListView(
              children: [
                _buildSection('Seasonal Products', data.seasonalProduct),
                _buildSection('Offers', data.offer),
                _buildSection('NewProducts', data.newProducts),
                _buildSection('NewReal', data.newReal),
                _buildSection('NewRod', data.newRod),
                _buildSection('NewLine', data.newLine),
                _buildSection('NewLure', data.newLure),
                _buildSection('NewAccessories', data.newAccessories),
                _buildSection('NewTerminal', data.newTerminal),
                _buildSection('NewApparel', data.newApparel),
                _buildSection('NewSpare', data.newSpare),
                _buildSection('Featured', data.featured),
                _Brandd('Brand',data.brands),
                _Brandd('featBrands',data.featBrands)
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Product> products) {
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
<<<<<<< HEAD
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 10.h,),
        Padding(
           padding: EdgeInsets.symmetric(horizontal: 13.w),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 items per row
              crossAxisSpacing: 12, // Space between columns
              mainAxisSpacing: 12, // Space between rows
              childAspectRatio: 0.8, // Adjust the aspect ratio for the cards
            ),
            shrinkWrap: true, // Allow GridView to fit its height
            physics: const NeverScrollableScrollPhysics(), // Disable scrolling (handled by parent ListView)
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return GestureDetector(
                // onTap: () {
                //   // Navigate to a product details page (if needed)
                //   Get.to(() => Productview(
                //     name: product.name,
                //     image: product.productImage,
                //     price: product.productPrice.toString(),
                //     description: product.description ?? '',
                //   ));
                // },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 5,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(height: 10.h),
                        Image.network(
                          "${ImageUrl}/${product.productImage}",
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 50),
                        ),
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                        // Text(product.productId,style: TextStyle(
                        //   fontSize: 12,
                        //   fontWeight: FontWeight.bold,
                        // ),
                        //   textAlign: TextAlign.center,
                        //   maxLines: 2,
                        // ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\₹${product.productPrice}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.green,
                              ),
                            ),
                            // RatingBar.builder(
                            //   // initialRating: product.rating ?? 0.0,
                            //   minRating: 1,
                            //   direction: Axis.horizontal,
                            //   itemCount: 5,
                            //   itemSize: 10,
                            //   itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                            //   glowColor: Colors.yellow,
                            //   onRatingUpdate: (rating) {},
                            //   itemBuilder: (context, _) => const Icon(
                            //     Icons.star,
                            //     color: Colors.amber,
                            //   ),
                            // ),
                          ],
                        ),
                      ],
                    ),
                  ),
=======
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 200, // Fixed height for horizontal scrolling
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      "https://tackletips.in/uploads/product/${product.productImage}",
                      width: 150,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 100),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        product.name,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'Price: \$${product.productPrice}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
                ),
              );
            },
          ),
        ),
      ],
    );
  }


<<<<<<< HEAD
  Widget Brandd(List<Brand> brand) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 50.h,
=======
  Widget _Brandd(String title, List<Brand> brand) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 200, // Fixed height for horizontal scrolling
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: brand.length,
            itemBuilder: (context, index) {
              final product = brand[index];
<<<<<<< HEAD
              // return Card(
              //   margin: const EdgeInsets.all(8.0),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Image.network(
              //         "https://tackletips.in/uploads/brands/logo/${product.brandImage}",
              //         width: 150,
              //         height: 100,
              //         fit: BoxFit.cover,
              //         errorBuilder: (context, error, stackTrace) =>
              //         const Icon(Icons.broken_image, size: 100),
              //       ),
              //     ],
              //   ),
              // );
              return GestureDetector(
                onTap: () {
                  print("Tapped Brand ID: ${product.id}");
                  // You can navigate or perform other actions here
                  // Get.to(BrandProductsPage(
                  //   brandName: product.brandName, // Ensure this field exists
                  // ));
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Container(
                    width: 140.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 4,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.network(
                      "https://tackletips.in/uploads/brands/logo/${product.brandImage}",
                      width: 138.w,
                      height: 80.h,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.image_outlined);
                      },
                    ),
                  ),
                ),
              );

=======
              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      "https://tackletips.in/uploads/brands/${product.brandImage}",
                      width: 150,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 100),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        product.name,
                        style: const TextStyle(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'Description:${product.description}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
            },
          ),
        ),
      ],
    );
  }
<<<<<<< HEAD
  Widget categoryy( List<Category> category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Category",style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),)
          ],
        ),
        SizedBox(height: 16.h),
        GridView.builder(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 15,
            mainAxisExtent: 90,
            // childAspectRatio: 0.8,
          ),
          itemCount: category.length,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final item = category[index];
            final ImageUrl = "https://tackletips.in/uploads/category/${item.catImage}";
            return GestureDetector(
              // onTap: () {
              //   final products = controller.getProductsByCategory(item['name']!);
              //   Get.to(() => CategoryProductsPage(
              //     categoryName: item['name'].toString(),
              //     products: products,
              //   ));
              // },
              child: Column(
                children: [
                  Container(
                    width: 60.w,
                    height: 52.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(30.r),
                      color: Colors.white,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30.r), // Match the container's border
                      child: Image.network(
                        ImageUrl,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.image_not_supported_outlined,
                            size: 30.w,
                            color: Colors.grey.shade400,
                          );
                        },
                      ),
                    ),
                  ),
                  Text(item.name.toString(),style: TextStyle(fontSize: 10.sp),)
                ],
              ),
            );
          },
        ),
      ],
    );
}
}
=======
}



>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
