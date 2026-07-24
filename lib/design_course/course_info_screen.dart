import 'package:best_flutter_ui_templates/design_course/design_course_app_theme.dart';
import 'package:best_flutter_ui_templates/screens/product_detail_screen.dart';
import 'package:flutter/material.dart';

/// Legacy course info entry — redirects to API-backed product detail when slug is known.
class CourseInfoScreen extends StatelessWidget {
  const CourseInfoScreen({super.key, this.slug});

  final String? slug;

  @override
  Widget build(BuildContext context) {
    if (slug != null && slug!.isNotEmpty) {
      return ProductDetailScreen(
        slug: slug!,
        fallbackAsset: 'assets/design_course/webInterFace.png',
      );
    }

    return Scaffold(
      backgroundColor: DesignCourseAppTheme.nearlyWhite,
      appBar: AppBar(title: const Text('Course')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Open a course from the catalog to see live product details.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
