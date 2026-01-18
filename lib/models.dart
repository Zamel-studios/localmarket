class Category {
  final String id;
  final String nameAr;
  final String descriptionAr;
  final String icon;
  final String image;

  Category({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.icon,
    required this.image,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      nameAr: json['name_ar'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      icon: json['icon'] ?? '🔧',
      image: json['image'] ?? '',
    );
  }
}

class Product {
  final String id;
  final String nameAr;
  final String descriptionAr;
  final String categoryId;
  final double price;
  final String unit;
  final String image;
  final List<String> images;
  final bool customizable;
  final List<String> features;
  final Map<String, dynamic>? customOptions;

  Product({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.categoryId,
    required this.price,
    required this.unit,
    required this.image,
    required this.images,
    this.customizable = false,
    this.features = const [],
    this.customOptions,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      nameAr: json['name_ar'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      categoryId: json['category_id'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'قطعة',
      image: json['image'] ?? '',
      images: List<String>.from(json['images'] ?? [json['image'] ?? '']),
      customizable: json['customizable'] ?? false,
      features: List<String>.from(json['features'] ?? []),
      customOptions: json['custom_options'],
    );
  }
}

class Service {
  final String id;
  final String nameAr;
  final String descriptionAr;
  final String icon;
  final String image;
  final double? basePrice;
  final String priceNote;
  final List<String> includes;

  Service({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.icon,
    required this.image,
    this.basePrice,
    required this.priceNote,
    this.includes = const [],
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? '',
      nameAr: json['name_ar'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      icon: json['icon'] ?? '⚙️',
      image: json['image'] ?? '',
      basePrice: json['base_price']?.toDouble(),
      priceNote: json['price_note'] ?? 'حسب الطلب',
      includes: List<String>.from(json['includes'] ?? []),
    );
  }
}

class CartItem {
  final Product product;
  int quantity;
  final Map<String, dynamic>? customization;
  final String? notes;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.customization,
    this.notes,
  });

  double get totalPrice => product.price * quantity;
}