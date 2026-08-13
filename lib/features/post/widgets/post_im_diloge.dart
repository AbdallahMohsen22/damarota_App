import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theming/colors.dart';

class PostImDiloge extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final bool isPreview;

  const PostImDiloge({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.isPreview = false,
  });

  @override
  State<PostImDiloge> createState() => _PostImDilogeState();
}

class _PostImDilogeState extends State<PostImDiloge> {
  late PageController _pageController;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;
    final imageHeight = isLandscape ? double.infinity : screenSize.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black, // Standard for image viewers
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: [
            SizedBox(
              height: imageHeight,
              width: screenSize.width,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) => setState(() => currentIndex = index),
                itemBuilder: (context, index) {
                  final imagePath = widget.images[index];
                  return Center(
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: widget.isPreview
                          ? Image.file(
                              File(imagePath),
                              height: imageHeight,
                              width: screenSize.width,
                              fit: BoxFit.contain,
                            )
                          : CachedNetworkImage(
                              imageUrl: "${ApiConstants.imageApi}$imagePath",
                              height: imageHeight,
                              width: screenSize.width,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const Center(
                                  child: CupertinoActivityIndicator()),
                              errorWidget: (context, url, error) => Icon(
                                Icons.error_outline,
                                // ✅ FIX: Theme-aware error icon
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedSmoothIndicator(
                    activeIndex: currentIndex,
                    count: widget.images.length,
                    effect: ScrollingDotsEffect(
                      dotHeight: 8.0,
                      dotWidth: 8.0,
                      // ✅ FIX: Theme-aware dot colors
                      activeDotColor:
                          isDark ? Colors.grey[400]! : Colors.grey[700]!,
                      dotColor: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
