class ApiResponse {
  final List<Product> seasonalProduct;
  final List<Product> offer;
  final List<Product> newProducts;
  final List<Product> newReal;
  final List<Product> newRod;
  final List<Product> newLine;
  final List<Product> newLure;
  final List<Product> newAccessories;
  final List<Product> newTerminal;
  final List<Product> newApparel;
  final List<Product> newSpare;
  final List<Product> featured;
  final List<Slider> slider;
  final List<Brand> featBrands;
  final List<Brand> brands;
  final List<Category> category;
  final List<Blog> blog;
  final List<Testimonial> testimonial;

  ApiResponse({
    required this.seasonalProduct,
    required this.offer,
    required this.newProducts,
    required this.newReal,
    required this.newRod,
    required this.newLine,
    required this.newLure,
    required this.newAccessories,
    required this.newTerminal,
    required this.newApparel,
    required this.newSpare,
    required this.featured,
    required this.slider,
    required this.featBrands,
    required this.brands,
    required this.category,
    required this.blog,
    required this.testimonial,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      seasonalProduct: List<Product>.from(
          json['seasonal_product'].map((x) => Product.fromJson(x))),
      offer: List<Product>.from(json['offer'].map((x) => Product.fromJson(x))),
      newProducts: List<Product>.from(json['new'].map((x) => Product.fromJson(x))),
      newReal: List<Product>.from(json['new_real'].map((x) => Product.fromJson(x))),
      newRod: List<Product>.from(json['new_rod'].map((x) => Product.fromJson(x))),
      newLine: List<Product>.from(json['new_line'].map((x) => Product.fromJson(x))),
      newLure: List<Product>.from(json['new_lure'].map((x) => Product.fromJson(x))),
      newAccessories: List<Product>.from(json['new_accesories'].map((x) => Product.fromJson(x))),
      newTerminal: List<Product>.from(json['new_terminal'].map((x) => Product.fromJson(x))),
      newApparel: List<Product>.from(json['new_apparel'].map((x) => Product.fromJson(x))),
      newSpare: List<Product>.from(json['new_spare'].map((x) => Product.fromJson(x))),
      featured: List<Product>.from(json['featured'].map((x) => Product.fromJson(x))),
      slider: List<Slider>.from(json['slider'].map((x) => Slider.fromJson(x))),
      featBrands: List<Brand>.from(json['feat_brands'].map((x) => Brand.fromJson(x))),
      brands: List<Brand>.from(json['brands'].map((x) => Brand.fromJson(x))),
      category: List<Category>.from(json['category'].map((x) => Category.fromJson(x))),
      blog: List<Blog>.from(json['blog'].map((x) => Blog.fromJson(x))),
      testimonial: List<Testimonial>.from(json['testimonial'].map((x) => Testimonial.fromJson(x))),
    );
  }
}

class Product {
  final int id;
  final String productId;
  final String name;
  final String subName;
  final String productImage;
  final int productPrice;
  final int productPriceOffer;
  final String webStock;
  final int offerProduct;
  final String productSlug;

  Product({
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

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0, // Provide a default value
      productId: json['product_id'] ?? '',
      name: json['name'] ?? '',
      subName: json['sub_name'] ?? '',
      productImage: json['product_image'] ?? '',
      productPrice: (json['product_price'] ?? 0).toInt(), // Convert to int if it's double
      productPriceOffer: (json['product_price_offer'] ?? 0).toInt(), // Convert to int
      webStock: json['web_stock'] ?? '',
      offerProduct: (json['offer_product'] ?? 0).toInt(),
      productSlug: json['product_slug'] ?? '',
    );
  }
}


class Slider {
  final int imgId;
  final String? imgName; // Nullable
  final String? imgFor;  // Nullable
  final String? url;     // Nullable

  Slider({
    required this.imgId,
    this.imgName,
    this.imgFor,
    this.url,
  });

  factory Slider.fromJson(Map<String, dynamic> json) {
    return Slider(
      imgId: json['img_id'] ?? 0, // Provide a default value for non-nullable fields
      imgName: json['img_name']??'',   // Map to the correct JSON key
      imgFor: json['img_for']??'',     // Nullable field
      url: json['url']??'',            // Nullable field
    );
  }
}


class Brand {
  final int id;
  final String name;
  final String? description;
  final String brandImage;
  final String urlWord;

  Brand({
    required this.id,
    required this.name,
    required this.description,
    required this.brandImage,
    required this.urlWord,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      brandImage: json['brand_image'],
      urlWord: json['url_word'],
    );
  }
}

class Category {
  final int id;
  final String name;
  final String catImage;

  Category({
    required this.id,
    required this.name,
    required this.catImage,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      catImage: json['cat_image']
    );
  }
}

class Blog {
  final int blogId;
  final String blogTitle;
  final String blogImage;
  final String blogPostedBy;

  Blog({
    required this.blogId,
    required this.blogTitle,
    required this.blogImage,
    required this.blogPostedBy,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      blogId: json['blog_id'],
      blogTitle: json['blog_title'],
      blogImage: json['blog_image'],
      blogPostedBy: json['blog_posted_by'],
    );
  }
}

class Testimonial {
  final int testimonialId;
  final String testimonialAuthor;
  final String testimonialCategory;
  final String testimonialDesc;

  Testimonial({
    required this.testimonialId,
    required this.testimonialAuthor,
    required this.testimonialCategory,
    required this.testimonialDesc,
  });

  factory Testimonial.fromJson(Map<String, dynamic> json) {
    return Testimonial(
      testimonialId: json['testimonial_id'],
      testimonialAuthor: json['testimonial_author'],
      testimonialCategory: json['testimonial_category'],
      testimonialDesc: json['testimonial_desc'],
    );
  }
}