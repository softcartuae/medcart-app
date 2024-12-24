import 'dart:convert';
import 'package:fishing_tackles/presentation/ProductView/ProductView.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:http/http.dart' as http;

import 'core/constants/Rest.dart';

class BrandProductsPagesss extends StatefulWidget {
  final int BrandId;
  final String brandName;
  BrandProductsPagesss(
      {super.key, required this.BrandId, required this.brandName});

  @override
  _BrandProductsPagesssState createState() => _BrandProductsPagesssState();
}

class _BrandProductsPagesssState extends State<BrandProductsPagesss> {
  List<BrandProduct> _products = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    final url =
        '${RestApi.Base_URL}/api/brand-products?brand_id=${widget.BrandId}&page=$_currentPage';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        print(widget.BrandId);
        print(response.request);
        final jsonResponse = json.decode(response.body);
        final productsResponse = BrandProductsResponse.fromJson(jsonResponse);

        setState(() {
          _products.addAll(productsResponse.product?.products ?? []);
          _hasMore = (_products.length < productsResponse.product!.total);
          if (_hasMore) _currentPage++;
        });
      } else {
        print('Error fetching data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
       iconTheme: IconThemeData(color: Colors.white) ,
        title: Text(
          widget.brandName,
          style: TextStyle(color: Colors.white,fontWeight: FontWeight.w700), // Ensure the text is visible on the gradient
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black,
                Colors.grey.shade700,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      body: _products.isEmpty
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
            padding: EdgeInsets.symmetric(horizontal: 7.w,vertical: 5.h),
            child: GridView.builder(
                controller: _scrollController(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: .8,
                ),
                itemCount: _products.length +
                    (_hasMore ? 1 : 0), // Add loader for pagination
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.vertical,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  if (index < _products.length) {
                    final product = _products[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => Productview(
                          name: product.name.toString(),
                          image: product.productImage.toString(),
                          price: product.productPrice.toString(),
                          description: product.toString(),
                        ));
                      },
                      child: IntrinsicHeight(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            // boxShadow: [
                            //   BoxShadow(
                            //     color: Colors.grey.shade200,
                            //     blurRadius: 5,
                            //     spreadRadius: 2,
                            //   ),
                            // ],
                            border: Border.all(
                              color: Colors.black,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Image.network(
                                  '${RestApi.Image_Url}/product/thumb_images/${product.productImage}',
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.error),
                                ),
                                Text(
                                  product.name.toString(),
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '\₹${product.productPrice}',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  } else {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                },
              ),
          ),
    );
  }

  ScrollController _scrollController() {
    final scrollController = ScrollController();

    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !_isLoading) {
        _fetchProducts();
      }
    });

    return scrollController;
  }
}

class BrandProductsResponse {
  final BrandInner? brand;
  final ProductData? product;
  final bool success;
  final List<dynamic> messages;

  BrandProductsResponse({
    required this.brand,
    required this.product,
    required this.success,
    required this.messages,
  });

  factory BrandProductsResponse.fromJson(Map<String, dynamic> json) {
    return BrandProductsResponse(
      brand: json['data']['brand'] != null
          ? BrandInner.fromJson(json['data']['brand'])
          : null,
      product: json['data']['product'] != null
          ? ProductData.fromJson(json['data']['product'])
          : null,
      success: json['success'],
      messages: json['messages'],
    );
  }
}

class BrandInner {
  final int id;
  final String name;
  final String? description;
  final int userId;
  final String brandImage;
  final int featured;
  final String urlWord;
  final String createdAt;
  final String updatedAt;

  BrandInner({
    required this.id,
    required this.name,
    this.description,
    required this.userId,
    required this.brandImage,
    required this.featured,
    required this.urlWord,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BrandInner.fromJson(Map<String, dynamic> json) {
    return BrandInner(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      userId: json['user_id'],
      brandImage: json['brand_image'],
      featured: json['featured'],
      urlWord: json['url_word'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class ProductData {
  final int currentPage;
  final List<BrandProduct> products;
  final int total;

  ProductData({
    required this.currentPage,
    required this.products,
    required this.total,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      currentPage: json['current_page'],
      products: List<BrandProduct>.from(
        json['data'].map((product) => BrandProduct.fromJson(product)),
      ),
      total: json['total'],
    );
  }
}

class BrandProduct {
  final int id;
  final String productId;
  final String name;
  final String subName;
  final String productImage;
  final double productPrice;
  final double productPriceOffer;
  final String webStock;
  final int offerProduct;
  final String productSlug;

  BrandProduct({
    required this.id,
    required this.productId,
    required this.name,
    required this.subName,
    required this.productImage,
    required this.productPrice,
    required this.productPriceOffer,
    required this.webStock,
    required this.offerProduct,
    required this.productSlug,
  });

  factory BrandProduct.fromJson(Map<String, dynamic> json) {
    return BrandProduct(
      id: json['id'],
      productId: json['product_id'],
      name: json['name'],
      subName: json['sub_name'],
      productImage: json['product_image'],
      productPrice: json['product_price'].toDouble(),
      productPriceOffer: json['product_price_offer'].toDouble(),
      webStock: json['web_stock'],
      offerProduct: json['offer_product'],
      productSlug: json['product_slug'],
    );
  }
}
