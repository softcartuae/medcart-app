import 'dart:convert';
import 'package:fishing_tackles/core/constants/Rest.dart';
import 'package:fishing_tackles/tst1.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

class CatProPage extends StatefulWidget {
  final int CatId;
  final String catName;
  CatProPage({super.key, required this.CatId, required this.catName});

  @override
  _CatProPageState createState() => _CatProPageState();
}

class _CatProPageState extends State<CatProPage> {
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
        '${RestApi.Base_URL}/api/category-products?category_id=${widget.CatId}&page=$_currentPage';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        print(widget.CatId);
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
          widget.catName,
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
                  childAspectRatio: 0.8,
                ),
                itemCount: _products.length + (_hasMore ? 1 : 0),
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.vertical,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  if (index < _products.length) {
                    final product = _products[index];
                    return GestureDetector(
                      onTap: () {},
                      child: IntrinsicHeight(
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
                            border: Border.all(color: Colors.black)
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
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\₹${product.productPrice}',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.green,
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
                    return Center(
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
