<<<<<<< HEAD
=======
import 'dart:convert';
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
<<<<<<< HEAD
import 'package:get/get_core/src/get_main.dart';

import '../../data/models/brand_models.dart';
import '../../data/models/category_models.dart';
=======
import 'package:http/http.dart' as http;
import '../home_screen/model/Home_Model.dart';
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
import 'BrandProducts.dart';

class Brandpage extends StatelessWidget {
  Brandpage({super.key});

<<<<<<< HEAD
  final BrandModel brandModel = BrandModel();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60.h,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: brandModel.imageUrls.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Get.to(BrandProductsPage(
                  brandName: brandModel.text1[index], // Provide a brand name
                  products: brandModel.brandProducts[index], // Pass the products
                ),);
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
                    brandModel.imageUrls[index],
                    width: 138.w,
                    height: 80.h,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
=======
  Future<List<Brand>> fetchBrands() async {
    const String url = 'https://tackletips.in/api/index'; // Update with your API URL
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> brandList = data['data']['brands'];
        return brandList.map((brand) => Brand.fromJson(brand)).toList();
      } else {
        throw Exception('Failed to load brand data');
      }
    } catch (e) {
      print('Error fetching brand data: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Brand>>(
      future: fetchBrands(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No brands available'));
        } else {
          final brands = snapshot.data!;
          return _Brandd('Brand', brands);
        }
      },
    );
  }

  Widget _Brandd(String title, List<Brand> brands) {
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
          height: 60.h,// Fixed height for horizontal scrolling
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: brands.length,
              itemBuilder: (context, index) {
                final brand = brands[index];
                return GestureDetector(
                  onTap: () {
                    // Get.to(BrandProductsPage(
                    //   brandName: brand.name,
                    //   // products: brand.products, // Ensure this field exists in your model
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
                       "https://tackletips.in/uploads/brands/logo/${brand.brandImage}",
                        width: 138.w,
                        height: 80.h,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
