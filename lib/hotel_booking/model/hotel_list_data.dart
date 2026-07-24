import 'package:best_flutter_ui_templates/models/api_models.dart';

class HotelListData {
  HotelListData({
    this.id,
    this.slug,
    this.imagePath = '',
    this.titleTxt = '',
    this.subTxt = '',
    this.dist = 1.8,
    this.reviews = 80,
    this.rating = 4.5,
    this.perNight = 180,
    this.isNetworkImage = false,
  });

  int? id;
  String? slug;
  String imagePath;
  String titleTxt;
  String subTxt;
  double dist;
  double rating;
  int reviews;
  int perNight;
  bool isNetworkImage;

  factory HotelListData.fromProduct(ProductModel product, {int index = 0}) {
    final fallbackAssets = <String>[
      'assets/hotel/hotel_1.png',
      'assets/hotel/hotel_2.png',
      'assets/hotel/hotel_3.png',
      'assets/hotel/hotel_4.png',
      'assets/hotel/hotel_5.png',
    ];

    final hasNetwork = product.hasNetworkImage;
    return HotelListData(
      id: product.id,
      slug: product.slug,
      imagePath: hasNetwork
          ? product.image!
          : fallbackAssets[index % fallbackAssets.length],
      titleTxt: product.name,
      subTxt: product.subtitle ?? product.location ?? '',
      dist: product.distance ?? 0,
      reviews: product.reviewsCount,
      rating: product.rating,
      perNight: product.price.round(),
      isNetworkImage: hasNetwork,
    );
  }

  static List<HotelListData> hotelList = <HotelListData>[
    HotelListData(
      imagePath: 'assets/hotel/hotel_1.png',
      titleTxt: 'Grand Royal Hotel',
      subTxt: 'Wembley, London',
      dist: 2.0,
      reviews: 80,
      rating: 4.4,
      perNight: 180,
    ),
    HotelListData(
      imagePath: 'assets/hotel/hotel_2.png',
      titleTxt: 'Queen Hotel',
      subTxt: 'Wembley, London',
      dist: 4.0,
      reviews: 74,
      rating: 4.5,
      perNight: 200,
    ),
    HotelListData(
      imagePath: 'assets/hotel/hotel_3.png',
      titleTxt: 'Grand Royal Hotel',
      subTxt: 'Wembley, London',
      dist: 3.0,
      reviews: 62,
      rating: 4.0,
      perNight: 60,
    ),
    HotelListData(
      imagePath: 'assets/hotel/hotel_4.png',
      titleTxt: 'Queen Hotel',
      subTxt: 'Wembley, London',
      dist: 7.0,
      reviews: 90,
      rating: 4.4,
      perNight: 170,
    ),
    HotelListData(
      imagePath: 'assets/hotel/hotel_5.png',
      titleTxt: 'Grand Royal Hotel',
      subTxt: 'Wembley, London',
      dist: 2.0,
      reviews: 240,
      rating: 4.5,
      perNight: 200,
    ),
  ];
}
