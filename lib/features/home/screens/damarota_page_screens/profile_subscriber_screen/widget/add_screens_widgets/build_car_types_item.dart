import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theming/styles.dart';
import '../../../../../../post_plate_jobs_form/add/add_post_screen.dart';

class BuildCarTypesItem extends StatelessWidget {
  const BuildCarTypesItem({
    super.key,
    required this.images,
    required this.index,
    required this.titles,
  });

  final String images;
  final String titles;
  final int index;

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () {
          final List<String> allBodyTypes = [
            "Micro",
            "Hatch",
            "Cuv",
            "Mpv",
            "Suv",
            "Pick",
            "Coupe",
            "Convertible",
            "Sedan",
            "Station",
            "Limousine",
          ];

          if (index >= 0 && index < allBodyTypes.length) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddPostScreenNew(
                  bodyType: allBodyTypes[index],
                  motorWorld: "Light and Medium Motors",
                ),
              ),
            );
          }
        },
        child: Stack(
          children: [
            Image.asset(
              images.trim(),
              width: 62.w,
              height: 80.h,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.broken_image,
                size: 40.w,
                color: ColorsManager.deepGold(context),
              ),
            ),
            Positioned(
              bottom: 5,
                left: 0,
                right: 0,
                child: Text(
                  titles,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                style: TextStyles.font9BlackBold(context).copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 9.sp,
                ),
              ),
            ),
          ],
        ));
  }
}
// class BuildCarTypesItem extends StatelessWidget {
//   const BuildCarTypesItem({
//     super.key,
//     required this.images,
//     required this.index,
//     required this.titles,
//   });
//
//   final String images;
//   final String titles;
//   final int index;
//
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: () {
//         if (index == 0) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Micro",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 1) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Hatch",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 2) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Cuv",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 3) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Mpv",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 4) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Suv",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 5) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Pick",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 6) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Coupe",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 7) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Convertible",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 8) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Sedan",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 9) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Station",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         } else if (index == 10) {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => const AddPostScreen(
//                   isAddPost: true,
//                   bodyType: "Limousine",
//                   motorWorld: "Light and Medium Motors",
//                 ),
//               ));
//         }
//       },
//       child: SizedBox(
//         height: 40,
//         // margin: const EdgeInsets.symmetric(horizontal: 8),
//         child: Column(
//           children: [
//             Image.network(
//               images,
//               width: 34,
//               height: 34,
//               fit: BoxFit.cover,
//               errorBuilder: (context, error, stackTrace) {
//                 return const Icon(Icons.broken_image, size: 34, color: Colors.grey);
//               },
//               loadingBuilder: (context, child, loadingProgress) {
//                 if (loadingProgress == null) return child;
//                 return const SizedBox(
//                   width: 34,
//                   height: 34,
//                   child: Center(
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 );
//               },
//             ),
//
//             // Image.network(
//             //   images,
//             //   width: 34,
//             //   height: 34,
//             //   fit: BoxFit.cover,
//             // ),
//             // SizedBox(width: 10.w,),
//             Text(
//               titles,
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /*
// https://cdn4.iconfinder.com/data/icons/car-silhouettes/1000/minivan-512.png
// https://cdn4.iconfinder.com/data/icons/car-silhouettes/1000/van-512.png
//  */
