import 'package:best_flutter_ui_templates/hotel_booking/calendar_popup_view.dart';
import 'package:best_flutter_ui_templates/providers/auth_provider.dart';
import 'package:best_flutter_ui_templates/screens/login_screen.dart';
import 'package:best_flutter_ui_templates/services/product_service.dart';
import 'package:best_flutter_ui_templates/services/review_service.dart';
import 'package:best_flutter_ui_templates/widgets/app_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/api_models.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.slug,
    this.fallbackAsset = 'assets/hotel/hotel_1.png',
    this.initialCheckIn,
    this.initialCheckOut,
  });

  final String slug;
  final String fallbackAsset;
  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductService _productService = ProductService();
  final ReviewService _reviewService = ReviewService();

  ProductModel? _product;
  List<ReviewModel> _reviews = [];
  bool _loading = true;
  bool _adding = false;
  String? _error;
  int _quantity = 1;
  int _galleryIndex = 0;
  late DateTime _checkIn;
  late DateTime _checkOut;

  @override
  void initState() {
    super.initState();
    _checkIn = widget.initialCheckIn ?? DateTime.now();
    _checkOut = widget.initialCheckOut ??
        DateTime.now().add(const Duration(days: 1));
    if (!_checkOut.isAfter(_checkIn)) {
      _checkOut = _checkIn.add(const Duration(days: 1));
    }
    _load();
  }

  int get _nights {
    final start = DateTime(_checkIn.year, _checkIn.month, _checkIn.day);
    final end = DateTime(_checkOut.year, _checkOut.month, _checkOut.day);
    final days = end.difference(start).inDays;
    return days < 1 ? 1 : days;
  }

  double get _lineTotal {
    final product = _product;
    if (product == null) return 0;
    if (product.isHotel) {
      return product.price * _nights * _quantity;
    }
    return product.price * _quantity;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final product = await _productService.fetchProduct(widget.slug);
      final reviews = await _reviewService.fetchReviews(widget.slug);
      if (!mounted) return;
      setState(() {
        _product = product;
        _reviews = reviews;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pickDates() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => CalendarPopupView(
        barrierDismissible: true,
        minimumDate: DateTime.now(),
        initialStartDate: _checkIn,
        initialEndDate: _checkOut,
        onApplyClick: (start, end) {
          setState(() {
            _checkIn = start;
            _checkOut = end;
          });
        },
        onCancelClick: () {},
      ),
    );
  }

  Future<void> _addToCart() async {
    final product = _product;
    if (product == null) return;

    if (product.isHotel && !_checkOut.isAfter(_checkIn)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select valid check-in/out dates')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (ok != true) return;
    }

    setState(() => _adding = true);
    final success = await auth.addToCart(
      product.id,
      quantity: _quantity,
      checkIn: product.isHotel ? _checkIn : null,
      checkOut: product.isHotel ? _checkOut : null,
    );
    if (!mounted) return;
    setState(() => _adding = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${product.name} added to cart'
              : (auth.error ?? 'Failed to add to cart'),
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    final auth = context.read<AuthProvider>();
    if (!await auth.requireLogin(context)) return;

    int rating = 5;
    final commentController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Write a review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RatingBar.builder(
                initialRating: 5,
                minRating: 1,
                allowHalfRating: false,
                itemCount: 5,
                itemSize: 28,
                itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (value) => rating = value.round(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Your comment',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (submitted != true || !mounted) return;

    try {
      await _reviewService.submitReview(
        slug: widget.slug,
        rating: rating,
        comment: commentController.text.trim(),
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted and waiting for admin approval'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Widget _gallery(ProductModel product) {
    final urls = product.imageUrls;
    if (urls.isEmpty) {
      return AppNetworkImage(
        url: null,
        fallbackAsset: widget.fallbackAsset,
        fit: BoxFit.cover,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: urls.length,
          onPageChanged: (i) => setState(() => _galleryIndex = i),
          itemBuilder: (_, index) => AppNetworkImage(
            url: urls[index],
            fallbackAsset: widget.fallbackAsset,
            fit: BoxFit.cover,
          ),
        ),
        if (urls.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                urls.length,
                (i) => Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _galleryIndex
                        ? Colors.white
                        : Colors.white.withOpacity(0.45),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final dateFmt = DateFormat('dd MMM yyyy');

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                            onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : product == null
                  ? const Center(child: Text('Product not found'))
                  : CustomScrollView(
                      slivers: [
                        SliverAppBar(
                          expandedHeight: 280,
                          pinned: true,
                          flexibleSpace: FlexibleSpaceBar(
                            background: _gallery(product),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (product.subtitle != null ||
                                    product.location != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    product.subtitle ?? product.location ?? '',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Icon(Icons.star,
                                        color: Colors.amber.shade700, size: 20),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${product.rating.toStringAsFixed(1)} (${product.reviewsCount})',
                                    ),
                                    const Spacer(),
                                    Text(
                                      product.isHotel
                                          ? 'Rp ${product.price.toStringAsFixed(0)} / night'
                                          : 'Rp ${product.price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                if (product.isHotel) ...[
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Stay dates',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: _pickDates,
                                    icon: const Icon(Icons.calendar_month),
                                    label: Text(
                                      '${dateFmt.format(_checkIn)} → ${dateFmt.format(_checkOut)} · $_nights night${_nights > 1 ? 's' : ''}',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Total: Rp ${_lineTotal.toStringAsFixed(0)} ($_nights × Rp ${product.price.toStringAsFixed(0)} × $_quantity room${_quantity > 1 ? 's' : ''})',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                                if (product.tags.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: product.tags
                                        .map((t) => Chip(label: Text(t)))
                                        .toList(),
                                  ),
                                ],
                                if (product.lessonCount != null) ...[
                                  const SizedBox(height: 8),
                                  Text('${product.lessonCount} lessons'),
                                ],
                                const SizedBox(height: 16),
                                const Text(
                                  'Description',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  product.description?.isNotEmpty == true
                                      ? product.description!
                                      : 'No description available.',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Text(
                                      product.isHotel ? 'Rooms' : 'Quantity',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: _quantity > 1
                                          ? () => setState(() => _quantity--)
                                          : null,
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                    ),
                                    Text('$_quantity',
                                        style: const TextStyle(fontSize: 16)),
                                    IconButton(
                                      onPressed: () =>
                                          setState(() => _quantity++),
                                      icon: const Icon(Icons.add_circle_outline),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Text(
                                      'Reviews',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: _submitReview,
                                      child: const Text('Write review'),
                                    ),
                                  ],
                                ),
                                if (_reviews.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    child: Text(
                                      'No reviews yet',
                                      style: TextStyle(
                                          color: Colors.grey.shade600),
                                    ),
                                  )
                                else
                                  ..._reviews.map(
                                    (r) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(r.userName ?? 'User'),
                                      subtitle: Text(r.comment ?? ''),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star,
                                              size: 16, color: Colors.amber),
                                          Text('${r.rating}'),
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 80),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
      bottomNavigationBar: product == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _adding ? null : _addToCart,
                  child: _adding
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          product.isHotel
                              ? 'Book · Rp ${_lineTotal.toStringAsFixed(0)}'
                              : 'Add to Cart · Rp ${_lineTotal.toStringAsFixed(0)}',
                        ),
                ),
              ),
            ),
    );
  }
}
