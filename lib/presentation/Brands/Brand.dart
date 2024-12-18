import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../home_screen/model/Home_Model.dart';
import 'BrandProducts.dart';

class Brandpage extends StatelessWidget {
  Brandpage({super.key});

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