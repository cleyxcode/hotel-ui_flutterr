import 'package:best_flutter_ui_templates/models/api_models.dart';

class Category {
  Category({
    this.id,
    this.slug,
    this.title = '',
    this.imagePath = '',
    this.lessonCount = 0,
    this.money = 0,
    this.rating = 0.0,
    this.isNetworkImage = false,
  });

  int? id;
  String? slug;
  String title;
  int lessonCount;
  int money;
  double rating;
  String imagePath;
  bool isNetworkImage;

  factory Category.fromProduct(ProductModel product, {int index = 0}) {
    final fallbackAssets = <String>[
      'assets/design_course/interFace1.png',
      'assets/design_course/interFace2.png',
      'assets/design_course/interFace3.png',
      'assets/design_course/interFace4.png',
    ];
    final hasNetwork = product.hasNetworkImage;
    return Category(
      id: product.id,
      slug: product.slug,
      title: product.name,
      lessonCount: product.lessonCount ?? 0,
      money: product.price.round(),
      rating: product.rating,
      imagePath: hasNetwork
          ? product.image!
          : fallbackAssets[index % fallbackAssets.length],
      isNetworkImage: hasNetwork,
    );
  }

  static List<Category> categoryList = <Category>[
    Category(
      imagePath: 'assets/design_course/interFace1.png',
      title: 'User interface Design',
      lessonCount: 24,
      money: 25,
      rating: 4.3,
    ),
    Category(
      imagePath: 'assets/design_course/interFace2.png',
      title: 'User interface Design',
      lessonCount: 22,
      money: 18,
      rating: 4.6,
    ),
    Category(
      imagePath: 'assets/design_course/interFace1.png',
      title: 'User interface Design',
      lessonCount: 24,
      money: 25,
      rating: 4.3,
    ),
    Category(
      imagePath: 'assets/design_course/interFace2.png',
      title: 'User interface Design',
      lessonCount: 22,
      money: 18,
      rating: 4.6,
    ),
  ];

  static List<Category> popularCourseList = <Category>[
    Category(
      imagePath: 'assets/design_course/interFace3.png',
      title: 'App Design Course',
      lessonCount: 12,
      money: 25,
      rating: 4.8,
    ),
    Category(
      imagePath: 'assets/design_course/interFace4.png',
      title: 'Web Design Course',
      lessonCount: 28,
      money: 208,
      rating: 4.9,
    ),
    Category(
      imagePath: 'assets/design_course/interFace3.png',
      title: 'App Design Course',
      lessonCount: 12,
      money: 25,
      rating: 4.8,
    ),
    Category(
      imagePath: 'assets/design_course/interFace4.png',
      title: 'Web Design Course',
      lessonCount: 28,
      money: 208,
      rating: 4.9,
    ),
  ];
}
