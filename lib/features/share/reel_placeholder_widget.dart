import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReelsLoadingPlaceholder extends StatelessWidget {
  const ReelsLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark background (video area)
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black,
        ),

        // Top content (header)
        Positioned(
          top: MediaQuery.of(context).padding.top + 16, // Adjust for status bar
          left: 16,
          right: 16,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile picture
              shimmerCircle(size: 32),

              const SizedBox(width: 8),

              // Username, location, and time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    shimmerBox(width: 100, height: 14), // Username
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        shimmerBox(width: 50, height: 10), // Time
                        const SizedBox(width: 4),
                        shimmerBox(width: 20, height: 10), // Views
                        const SizedBox(width: 4),
                        shimmerBox(width: 30, height: 10), // Location
                      ],
                    ),
                  ],
                ),
              ),

              // Follow button
              shimmerBox(width: 70, height: 20),
            ],
          ),
        ),

        // Play button
        Center(
          child: shimmerCircle(size: 60),
        ),

        // Description text
        Positioned(
          bottom: 100,
          left: 30,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: shimmerBox(width: double.infinity, height: 20),
          ),
        ),

        // Interaction buttons (footer)
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
                  (_) => shimmerCircle(size: 30),
            ),
          ),
        ),

        // Progress bar
        Positioned(
          bottom: 0,
          left: 16,
          right: 16,
          child: Shimmer.fromColors(
            baseColor: Colors.grey[800]!,
            highlightColor: Colors.grey[700]!,
            child: Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: Colors.grey[800],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget shimmerBox({double width = 100, double height = 10}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  Widget shimmerCircle({double size = 40}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey,
        ),
      ),
    );
  }
}