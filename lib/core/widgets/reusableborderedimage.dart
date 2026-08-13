// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:damarota_new/core/helpers/dimensions.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// import '../theming/colors.dart';

// class ReusableBorderedImage extends StatelessWidget {
//   final String imageUrl;
//   final double size;
//   final bool? withoutborder;
//   final bool? iccard;

//   const ReusableBorderedImage({
//     Key? key,
//     required this.imageUrl,
//     this.size = 35.0,
//     this.withoutborder = false,
//     this.iccard = false,
//   }) : super(key: key);

//   static const double fixedRadius = 5.0;

//   bool get _isAsset => !imageUrl.toLowerCase().startsWith('http');

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: iccard!
//           ? 20
//           : Dimensions.isTablet(context)
//               ? size
//               : 30,
//       width: size + 3.w,
//       decoration: BoxDecoration(
//         border: withoutborder!
//             ? null
//             : Border.all(
//                 color: Theme.of(context).colorScheme.primary,
//                 width: 1.0,
//               ),
//         borderRadius: BorderRadius.circular(fixedRadius),
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(fixedRadius),
//         child: _isAsset
//             ? Image.asset(
//                 imageUrl,
//                 height: size,
//                 width: size,
//                 color: Theme.of(context).colorScheme.primary,
//               )
//             : CachedNetworkImage(
//                 height: 30,
//                 width: size,
//                 imageUrl: imageUrl,
//                 fit: BoxFit.cover,
//                 placeholder: (context, url) => Center(
//                   child: Text(
//                     'Loading...',
//                     style: TextStyle(
//                       color: ColorsManager.deepGold(context),
//                       fontSize: 12.0.sp,
//                     ),
//                   ),
//                 ),
//                 errorWidget: (context, url, error) => const Icon(Icons.error),
//               ),
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/colors.dart';

class ReusableBorderedImage extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final bool? withoutborder;
  final bool? iccard;

  const ReusableBorderedImage({
    Key? key,
    required this.imageUrl,
    this.size = 35.0,
    this.withoutborder = false,
    this.iccard = false,
  }) : super(key: key);

  static const double fixedRadius = 5.0;

  bool get _isAsset {
    if (imageUrl == null || imageUrl!.isEmpty) return false;
    return !imageUrl!.toLowerCase().startsWith('http');
  }

  bool get _isNetwork {
    if (imageUrl == null || imageUrl!.isEmpty) return false;
    return imageUrl!.toLowerCase().startsWith('http');
  }

  @override
  Widget build(BuildContext context) {
    final double height = iccard!
        ? 20
        : Dimensions.isTablet(context)
        ? size
        : 30;

    return Container(
      height: height,
      width: size + 3.w,
      // decoration: BoxDecoration(
      //   border: withoutborder!
      //       ? null
      //       : Border.all(
      //           color: Theme.of(context).colorScheme.primary,
      //           width: 1.0,
      //         ),
      //   borderRadius: BorderRadius.circular(fixedRadius),
      // ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(fixedRadius),
        child: _buildImage(context, height),
      ),
    );
  }

  Widget _buildImage(BuildContext context, double height) {
    // ── No URL: gradient placeholder ──────────────────────────────
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(context, height);
    }

    // ── Asset image ───────────────────────────────────────────────
    if (_isAsset) {
      return Image.asset(
        imageUrl!,
        height: height,
        width: size,
        color: Theme.of(context).colorScheme.primary,
      );
    }

    // ── Network image ─────────────────────────────────────────────
    return CachedNetworkImage(
      height: height,
      width: size,
      imageUrl: imageUrl!,
      fit: BoxFit.fill,
      placeholder: (context, url) => _buildPlaceholder(context, height),
      errorWidget: (context, url, error) => _buildPlaceholder(context, height),
    );
  }

  Widget _buildPlaceholder(BuildContext context, double height) {
    return Container(
      height: height,
      width: size,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.person,
        size: height * 0.55,
        color: Colors.white.withValues(alpha: 0.85),
      ),
    );
  }
}
