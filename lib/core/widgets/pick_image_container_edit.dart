import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class PickImageContainerEdit extends StatelessWidget {
  final File? imageFile;
  final Widget? child; // 👈 الويدجيت اللي هنعرضه مكان الصورة أو الفيديو
  final Function()? getGalleryImage;
  final Function()? removeImage;

  const PickImageContainerEdit({
    super.key,
    required this.imageFile,
    this.child,
    required this.getGalleryImage,
    required this.removeImage,
  });

  @override
  Widget build(BuildContext context) {
    // Priority: new image file > child (old image/placeholder) > add button
    final hasNewImage = imageFile != null;
    final hasOldImageOrPlaceholder = child != null;
    final hasContent = hasNewImage || hasOldImageOrPlaceholder;

    return Column(
      children: [
        // إذا كانت هناك صورة جديدة أو قديمة أو placeholder
        if (hasContent)
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              Container(
                width: 80.w,
                height: 60.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(width: 1.5, color: Colors.grey),
                  color: Colors.transparent,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: hasNewImage
                      ? Image.file(
                          imageFile!,
                          width: 80.w,
                          height: 60.h,
                          fit: BoxFit.cover,
                        )
                      : child, // Show old image or placeholder
                ),
              ),
              IconButton(
                onPressed: removeImage,
                icon: CircleAvatar(
                  radius: 15.0.w,
                  backgroundColor: Colors.white.withOpacity(0.4),
                  child: FaIcon(
                    FontAwesomeIcons.xmark,
                    color: Colors.black,
                    size: 15.0,
                  ),
                ),
              ),
            ],
          )
        else
          // إذا لم توجد صورة، نظهر زر الإضافة
          Stack(
            alignment: AlignmentDirectional.center,
            children: [
              Container(
                width: 80.w,
                height: 60.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(width: 1.5, color: Colors.grey),
                  color: Colors.transparent,
                ),
              ),
              IconButton(
                onPressed: () async {
                  await getGalleryImage?.call();
                },
                icon: CircleAvatar(
                  radius: 15.0.w,
                  backgroundColor: Colors.black,
                  child: Icon(
                    Icons.add_a_photo,
                    color: Colors.white,
                    size: 13.0.w,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

//التصميم االاصلي
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
//
// class PickImageContainerEdit extends StatelessWidget {
//   final File? imageFile;
//   final Widget? child;
//   final Function()? getGalleryImage;
//   final Function()? removeImage;
//
//   const PickImageContainerEdit({
//     super.key,
//     required this.imageFile,
//     this.child,
//     required this.getGalleryImage,
//     required this.removeImage,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final hasContent = imageFile != null || child != null;
//
//     return SizedBox(
//       width: 80.w,
//       height: 60.h,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           // المحتوى الرئيسي (صورة أو child أو زر الإضافة)
//           Container(
//             width: double.infinity,
//             height: double.infinity,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(width: 1.5, color: Colors.grey),
//               color: Colors.transparent,
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: hasContent
//                   ? (child ?? _buildImageFile())
//                   : _buildAddButton(),
//             ),
//           ),
//
//           // زر الحذف (يظهر فقط عند وجود محتوى)
//           if (hasContent)
//             Positioned(
//               top: -10,
//               right: -10,
//               child: IconButton(
//                 padding: EdgeInsets.zero,
//                 constraints: BoxConstraints(),
//                 onPressed: removeImage,
//                 icon: CircleAvatar(
//                   radius: 15.0.w,
//                   backgroundColor: Colors.white.withOpacity(0.8),
//                   child: Icon(
//                     FontAwesomeIcons.xmark,
//                     color: Colors.black,
//                     size: 15.0,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildImageFile() {
//     return Image.file(
//       imageFile!,
//       width: double.infinity,
//       height: double.infinity,
//       fit: BoxFit.cover,
//     );
//   }
//
//   Widget _buildAddButton() {
//     return Center(
//       child: IconButton(
//         onPressed: getGalleryImage,
//         icon: CircleAvatar(
//           radius: 15.0.w,
//           backgroundColor: Colors.black,
//           child: Icon(
//             Icons.add_a_photo,
//             color: Colors.white,
//             size: 13.0.w,
//           ),
//         ),
//       ),
//     );
//   }
// }
