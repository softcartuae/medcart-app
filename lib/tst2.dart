import 'dart:convert';
import 'package:html/parser.dart' as htmlParser;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductPage extends StatefulWidget {
  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  late Future<Product> futureProduct;

  @override
  void initState() {
    super.initState();
    futureProduct = fetchProduct();
  }

  Future<Product> fetchProduct() async {
    final response = await http.get(Uri.parse('https://tackletips.in/api/product-view?id=5'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Product.fromJson(data['data']['prometa']);
    } else {
      throw Exception('Failed to load product');
    }
  }
  String convertHtmlToPlainText(String html) {
    final document = htmlParser.parse(html);
    return document.body?.text ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product Details')),
      body: Center(
        child: FutureBuilder<Product>(
          future: futureProduct,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else {
              final product = snapshot.data!;
              return SingleChildScrollView( // Add scrollable view
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network("https://tackletips.in/uploads/product/thumb_images/${product.productImage}"),
                    Padding(
                      padding: const EdgeInsets.all(16.0), // Add padding around the text
                      child: Text(
                        product.name,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center, // Center align the product name
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0), // Add horizontal padding
                      child: Text(
                        convertHtmlToPlainText(product.description),
                        textAlign: TextAlign.justify, // Justify the description text
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0), // Add padding around the price
                      child: Text(
                        'Price: \$${product.productPrice}',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center, // Center align the price
                      ),
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

class Product {
  final int id;
  final String hsncode;
  final String name;
  final String subName;
  final String itemType;
  final String description;
  final String barcode;
  final double productPrice;
  final String productImage;

  Product({
    required this.id,
    required this.hsncode,
    required this.name,
    required this.subName,
    required this.itemType,
    required this.description,
    required this.barcode,
    required this.productPrice,
    required this.productImage,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      hsncode: json['hsncode'],
      name: json['name'],
      subName: json['sub_name'],
      itemType: json['item_type'],
      description: json['description'],
      barcode: json['barcode'],
      productPrice: json['product_price'].toDouble(),
      productImage: json['product_image'],
    );
  }
}