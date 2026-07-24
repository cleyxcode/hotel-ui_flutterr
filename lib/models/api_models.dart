import '../api/api_config.dart';

class ProductModel {
  ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.price,
    required this.rating,
    required this.reviewsCount,
    this.sku,
    this.description,
    this.subtitle,
    this.image,
    this.gallery = const [],
    this.location,
    this.distance,
    this.lessonCount,
    this.stock = 0,
    this.isFeatured = false,
    this.isPopular = false,
    this.tags = const [],
  });

  final int id;
  final String name;
  final String slug;
  final String type;
  final String? sku;
  final String? description;
  final String? subtitle;
  final String? image;
  final List<String> gallery;
  final double price;
  final String? location;
  final double? distance;
  final double rating;
  final int reviewsCount;
  final int? lessonCount;
  final int stock;
  final bool isFeatured;
  final bool isPopular;
  final List<String> tags;

  bool get hasNetworkImage => image != null && image!.startsWith('http');

  bool get isHotel => type == 'hotel';

  List<String> get imageUrls {
    final urls = <String>[];
    if (image != null && image!.isNotEmpty) urls.add(image!);
    for (final g in gallery) {
      if (g.isNotEmpty && !urls.contains(g)) urls.add(g);
    }
    return urls;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final tagsJson = json['tags'];
    final galleryJson = json['gallery'];
    return ProductModel(
      id: json['id'] as int,
      name: (json['name'] ?? json['titleTxt'] ?? '') as String,
      slug: (json['slug'] ?? '') as String,
      type: (json['type'] ?? 'product') as String,
      sku: json['sku'] as String?,
      description: json['description'] as String?,
      subtitle: (json['subtitle'] ?? json['subTxt']) as String?,
      image: ApiConfig.resolveMediaUrl(
        (json['image'] ?? json['imagePath']) as String?,
      ),
      gallery: galleryJson is List
          ? galleryJson
              .map((e) => ApiConfig.resolveMediaUrl(e.toString()) ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      price: _toDouble(json['price'] ?? json['perNight'] ?? json['money']),
      location: json['location'] as String?,
      distance: json['distance'] != null || json['dist'] != null
          ? _toDouble(json['distance'] ?? json['dist'])
          : null,
      rating: _toDouble(json['rating']),
      reviewsCount: _toInt(json['reviews_count'] ?? json['reviews']),
      lessonCount: json['lesson_count'] != null || json['lessonCount'] != null
          ? _toInt(json['lesson_count'] ?? json['lessonCount'])
          : null,
      stock: _toInt(json['stock']),
      isFeatured: json['is_featured'] == true,
      isPopular: json['is_popular'] == true,
      tags: tagsJson is List
          ? tagsJson
                .map((e) => e is Map
                    ? (e['name'] ?? e['titleTxt'] ?? '').toString()
                    : e.toString())
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class CartItemModel {
  CartItemModel({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.price,
    required this.total,
    this.productName,
    this.productImage,
    this.productType,
    this.stock,
    this.checkIn,
    this.checkOut,
    this.nights,
  });

  final int id;
  final int productId;
  final int quantity;
  final double price;
  final double total;
  final String? productName;
  final String? productImage;
  final String? productType;
  final int? stock;
  final String? checkIn;
  final String? checkOut;
  final int? nights;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    return CartItemModel(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      quantity: json['quantity'] as int,
      price: ProductModel._toDouble(json['price']),
      total: ProductModel._toDouble(json['total']),
      productName: product?['name'] as String?,
      productImage: ApiConfig.resolveMediaUrl(product?['image'] as String?),
      productType: product?['type'] as String?,
      stock: product?['stock'] as int?,
      checkIn: json['check_in'] as String?,
      checkOut: json['check_out'] as String?,
      nights: json['nights'] != null ? ProductModel._toInt(json['nights']) : null,
    );
  }
}

class CartModel {
  CartModel({
    required this.id,
    required this.itemsCount,
    required this.subtotal,
    required this.items,
  });

  final int id;
  final int itemsCount;
  final double subtotal;
  final List<CartItemModel> items;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(CartItemModel.fromJson)
        .toList();
    return CartModel(
      id: json['id'] as int,
      itemsCount: ProductModel._toInt(json['items_count']),
      subtotal: ProductModel._toDouble(json['subtotal']),
      items: items,
    );
  }
}

class UserModel {
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.role,
  });

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String? role;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      avatar: ApiConfig.resolveMediaUrl(json['avatar'] as String?),
      role: json['role'] as String?,
    );
  }
}

class OrderItemModel {
  OrderItemModel({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.total,
    this.productId,
    this.productImage,
    this.checkIn,
    this.checkOut,
    this.nights,
  });

  final int id;
  final int? productId;
  final String productName;
  final String? productImage;
  final int quantity;
  final double price;
  final double total;
  final String? checkIn;
  final String? checkOut;
  final int? nights;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int,
      productId: json['product_id'] as int?,
      productName: (json['product_name'] ?? 'Product') as String,
      productImage: ApiConfig.resolveMediaUrl(json['product_image'] as String?),
      quantity: ProductModel._toInt(json['quantity']),
      price: ProductModel._toDouble(json['price']),
      total: ProductModel._toDouble(json['total']),
      checkIn: json['check_in'] as String?,
      checkOut: json['check_out'] as String?,
      nights: json['nights'] != null ? ProductModel._toInt(json['nights']) : null,
    );
  }
}

class OrderModel {
  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    this.statusLabel,
    this.subtotal,
    this.shippingCost,
    this.shippingAddress,
    this.notes,
    this.createdAt,
    this.items = const [],
  });

  final int id;
  final String orderNumber;
  final String status;
  final String? statusLabel;
  final double total;
  final double? subtotal;
  final double? shippingCost;
  final Map<String, dynamic>? shippingAddress;
  final String? notes;
  final String? createdAt;
  final List<OrderItemModel> items;

  bool get canCancel => status == 'pending';

  bool get canPay => status == 'pending';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'];
    return OrderModel(
      id: json['id'] as int,
      orderNumber: json['order_number'] as String,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String?,
      total: ProductModel._toDouble(json['total']),
      subtotal: json['subtotal'] != null
          ? ProductModel._toDouble(json['subtotal'])
          : null,
      shippingCost: json['shipping_cost'] != null
          ? ProductModel._toDouble(json['shipping_cost'])
          : null,
      shippingAddress: json['shipping_address'] is Map
          ? Map<String, dynamic>.from(json['shipping_address'] as Map)
          : null,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String?,
      items: itemsJson is List
          ? itemsJson
                .whereType<Map<String, dynamic>>()
                .map(OrderItemModel.fromJson)
                .toList()
          : const [],
    );
  }
}

class AddressModel {
  AddressModel({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.addressLine,
    required this.city,
    this.label,
    this.state,
    this.postalCode,
    this.country,
    this.isDefault = false,
  });

  final int id;
  final String? label;
  final String recipientName;
  final String phone;
  final String addressLine;
  final String city;
  final String? state;
  final String? postalCode;
  final String? country;
  final bool isDefault;

  String get summary {
    final parts = <String>[
      addressLine,
      city,
      if (state != null && state!.isNotEmpty) state!,
      if (country != null && country!.isNotEmpty) country!,
    ];
    return parts.join(', ');
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int,
      label: json['label'] as String?,
      recipientName: json['recipient_name'] as String,
      phone: json['phone'] as String,
      addressLine: json['address_line'] as String,
      city: json['city'] as String,
      state: json['state'] as String?,
      postalCode: json['postal_code'] as String?,
      country: json['country'] as String?,
      isDefault: json['is_default'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (label != null) 'label': label,
      'recipient_name': recipientName,
      'phone': phone,
      'address_line': addressLine,
      'city': city,
      if (state != null) 'state': state,
      if (postalCode != null) 'postal_code': postalCode,
      if (country != null) 'country': country,
      'is_default': isDefault,
    };
  }
}

class ReviewModel {
  ReviewModel({
    required this.id,
    required this.rating,
    this.comment,
    this.createdAt,
    this.userName,
    this.userAvatar,
  });

  final int id;
  final int rating;
  final String? comment;
  final String? createdAt;
  final String? userName;
  final String? userAvatar;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return ReviewModel(
      id: json['id'] as int,
      rating: ProductModel._toInt(json['rating']),
      comment: json['comment'] as String?,
      createdAt: json['created_at'] as String?,
      userName: user?['name'] as String?,
      userAvatar: ApiConfig.resolveMediaUrl(user?['avatar'] as String?),
    );
  }
}

class CategoryModel {
  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.image,
    this.type,
    this.productsCount,
  });

  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? image;
  final String? type;
  final int? productsCount;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      image: ApiConfig.resolveMediaUrl(json['image'] as String?),
      type: json['type'] as String?,
      productsCount: json['products_count'] != null
          ? ProductModel._toInt(json['products_count'])
          : null,
    );
  }
}

class BannerModel {
  BannerModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.image,
    this.link,
  });

  final int id;
  final String title;
  final String? subtitle;
  final String? image;
  final String? link;

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      image: ApiConfig.resolveMediaUrl(json['image'] as String?),
      link: json['link'] as String?,
    );
  }
}

class TagModel {
  TagModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
  });

  final int id;
  final String name;
  final String slug;
  final String type;

  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(
      id: json['id'] as int,
      name: (json['name'] ?? json['titleTxt'] ?? '') as String,
      slug: (json['slug'] ?? '') as String,
      type: (json['type'] ?? 'filter') as String,
    );
  }
}
