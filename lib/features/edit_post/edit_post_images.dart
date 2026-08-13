import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/networking/api_constants.dart';
import '../../core/widgets/pick_image_container_edit.dart';
import 'cuibt/edit_post_cuibt.dart';
import 'cuibt/edit_post_stste.dart';

class EditPostsImages extends StatefulWidget {
  const EditPostsImages({super.key});

  @override
  State<EditPostsImages> createState() => _EditPostsImagesState();
}

class _EditPostsImagesState extends State<EditPostsImages> {
  final ImagePicker picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final cubit = EditPostCubit.get(context)!;

    return BlocBuilder<EditPostCubit, EditPostState>(
      buildWhen: (previous, current) {
        // Always rebuild to ensure images are updated
        // This ensures the UI updates when images are added or removed
        return true;
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Row(
                children: List.generate(25, (index) {
                  final imageFile = cubit.getImageFile(index);
                  final oldImageUrl = index < cubit.oldImageUrls.length
                      ? cubit.oldImageUrls[index]
                      : null;

                  // Debug: Print image status
                  if (imageFile != null) {
                    print(
                        "🖼️ Index $index: New image file exists: ${imageFile.path}");
                  } else if (oldImageUrl != null) {
                    print(
                        "🌐 Index $index: Old image URL exists: $oldImageUrl");
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: PickImageContainerEdit(
                      imageFile:
                          imageFile, // Pass the new image file (null if no new image)
                      getGalleryImage: () =>
                          _showImageSourceDialog(context, cubit, index),
                      removeImage: () {
                        cubit.removeImage(index);
                      },
                      // Only pass child if there's an old image (not placeholder)
                      // If imageFile exists, child should be null (widget will show new image)
                      // If no imageFile and no oldImageUrl, child should be null (widget will show add button)
                      child: (imageFile == null && oldImageUrl != null)
                          ? buildImagePreview(
                              null, oldImageUrl) // Show old image only
                          : null, // Let widget handle new image or add button
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Show dialog to choose between camera and gallery
  Future<void> _showImageSourceDialog(
      BuildContext context, EditPostCubit cubit, int index) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await cubit.pickImage(index, picker,
                      source: ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take from Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await cubit.pickImage(index, picker,
                      source: ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildImagePreview(File? imageFile, String? oldImageUrl) {
    if (imageFile != null) {
      return Image.file(
        imageFile,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      );
    } else if (oldImageUrl != null) {
      return CachedNetworkImage(
        imageUrl: '${ApiConstants.imageApi}$oldImageUrl',
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      );
    } else {
      return const Icon(Icons.add_a_photo, size: 40, color: Colors.grey);
    }
  }
}


// class EditPostsImages extends StatefulWidget {
//   const EditPostsImages({super.key});
//
//   @override
//   State<EditPostsImages> createState() => _EditPostsImagesState();
// }
//
// class _EditPostsImagesState extends State<EditPostsImages> {
//   final ImagePicker picker = ImagePicker();
//
//   // 📷 متغيرات XFile لاختيار صور جديدة فقط
//   XFile? image1, image2, image3, image4, image5;
//   XFile? image6, image7, image8, image9, image10;
//
//   @override
//   Widget build(BuildContext context) {
//     final cubit = EditPostCubit.get(context)!;
//
//     return BlocBuilder<EditPostCubit, EditPostState>(
//       builder: (context, state) {
//         return Column(
//           children: [
//             SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 children: List.generate(10, (index) {
//                   return Padding(
//                     padding: EdgeInsets.only(right: 5.w),
//                     child: PickImageContainerEdit(
//                       imageFile: cubit.getImageFile(index),
//                       getGalleryImage: () => cubit.pickImage(index, picker),
//                       removeImage: () => cubit.removeImage(index),
//                       child: buildImagePreview(cubit, index),
//                     ),
//                   );
//                 }),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//   Widget buildImagePreview(EditPostCubit cubit, int index) {
//     final imageFile = cubit.getImageFile(index);
//     final oldImageUrl = index < cubit.oldImageUrls.length ? cubit.oldImageUrls[index] : null;
//
//     if (imageFile != null) {
//       return Image.file(
//         imageFile,
//         width: 100,
//         height: 100,
//         fit: BoxFit.cover,
//       );
//     } else if (oldImageUrl != null) {
//       return Image.network(
//         '${ApiConstants.imageApi}$oldImageUrl',
//         width: 100,
//         height: 100,
//         fit: BoxFit.cover,
//         loadingBuilder: (context, child, loadingProgress) {
//           if (loadingProgress == null) return child;
//           return const Center(child: CircularProgressIndicator());
//         },
//         errorBuilder: (_, error, stackTrace) {
//           return const Icon(Icons.error_outline, color: Colors.red);
//         },
//       );
//     } else {
//       return const Icon(Icons.add_a_photo, size: 40, color: Colors.grey);
//     }
//   }
//
//
//
//   Future<void> getGalleryImage1() async {
//     image1 = await picker.pickImage(source: ImageSource.gallery);
//     if (image1 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile1 = File(image1!.path);
//       });
//     }
//   }
//
//   void removeImage1() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile1 = null;
//     });
//   }
//
//   Future<void> getGalleryImage2() async {
//     image2 = await picker.pickImage(source: ImageSource.gallery);
//     if (image2 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile2 = File(image2!.path);
//       });
//     }
//   }
//
//   void removeImage2() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile2 = null;
//     });
//   }
//
//   Future<void> getGalleryImage3() async {
//     image3 = await picker.pickImage(source: ImageSource.gallery);
//     if (image3 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile3 = File(image3!.path);
//       });
//     }
//   }
//
//   void removeImage3() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile3 = null;
//     });
//   }
//
//   Future<void> getGalleryImage4() async {
//     image4 = await picker.pickImage(source: ImageSource.gallery);
//     if (image4 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile4 = File(image4!.path);
//       });
//     }
//   }
//
//   void removeImage4() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile4 = null;
//     });
//   }
//
//   Future<void> getGalleryImage5() async {
//     image5 = await picker.pickImage(source: ImageSource.gallery);
//     if (image5 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile5 = File(image5!.path);
//       });
//     }
//   }
//
//   void removeImage5() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile5 = null;
//     });
//   }
//
//   Future<void> getGalleryImage6() async {
//     image6 = await picker.pickImage(source: ImageSource.gallery);
//     if (image6 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile6 = File(image6!.path);
//       });
//     }
//   }
//
//   void removeImage6() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile6 = null;
//     });
//   }
//
//   Future<void> getGalleryImage7() async {
//     image7 = await picker.pickImage(source: ImageSource.gallery);
//     if (image7 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile7 = File(image7!.path);
//       });
//     }
//   }
//
//   void removeImage7() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile7 = null;
//     });
//   }
//
//   Future<void> getGalleryImage8() async {
//     image8 = await picker.pickImage(source: ImageSource.gallery);
//     if (image8 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile8 = File(image8!.path);
//       });
//     }
//   }
//
//   void removeImage8() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile8 = null;
//     });
//   }
//
//   Future<void> getGalleryImage9() async {
//     image9 = await picker.pickImage(source: ImageSource.gallery);
//     if (image9 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile9 = File(image9!.path);
//       });
//     }
//   }
//
//   void removeImage9() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile9 = null;
//     });
//   }
//
//   Future<void> getGalleryImage10() async {
//     image10 = await picker.pickImage(source: ImageSource.gallery);
//     if (image10 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile10 = File(image10!.path);
//       });
//     }
//   }
//
//   void removeImage10() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile10 = null;
//     });
//   }
// }
//




















// import 'dart:io';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_state.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../../../../../../core/helpers/spacing.dart';
// import '../../../../../../../core/widgets/pick_image_container.dart';
// import 'cuibt/edit_post_cuibt.dart';
// import 'cuibt/edit_post_stste.dart';
//
// class EditPostsImages extends StatefulWidget {
//   const EditPostsImages({super.key});
//
//   @override
//   State<EditPostsImages> createState() => _EditPostsImagesState();
// }
//
// class _EditPostsImagesState extends State<EditPostsImages> {
//   @override
//   Widget build(BuildContext context) {
//     EditPostCubit cubit=EditPostCubit.get(context)!;
//     return BlocConsumer<EditPostCubit, EditPostState>(
//       listener: (context, state) {
//         // TODO: implement listener
//       },
//       builder: (context, state) {
//         return Column(
//           children: [
//             SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   PickImageContainer(
//                       imageFile: cubit.imageFile1,
//                       getGalleryImage: getGalleryImage1,
//                       removeImage: removeImage1),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile2,
//                       getGalleryImage: getGalleryImage2,
//                       removeImage: removeImage2),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile3,
//                       getGalleryImage: getGalleryImage3,
//                       removeImage: removeImage3),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile4,
//                       getGalleryImage: getGalleryImage4,
//                       removeImage: removeImage4),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile5,
//                       getGalleryImage: getGalleryImage5,
//                       removeImage: removeImage5),
//                 ],
//               ),
//             ),
//
//             verticalSpace(2),
//             SingleChildScrollView(
//               physics: BouncingScrollPhysics(),
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   PickImageContainer(
//                       imageFile: cubit.imageFile6,
//                       getGalleryImage: getGalleryImage6,
//                       removeImage: removeImage6),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile7,
//                       getGalleryImage: getGalleryImage7,
//                       removeImage: removeImage7),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile8,
//                       getGalleryImage: getGalleryImage8,
//                       removeImage: removeImage8),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile9,
//                       getGalleryImage: getGalleryImage9,
//                       removeImage: removeImage9),
//                   horizontalSpace(5),
//                   PickImageContainer(
//                       imageFile: cubit.imageFile10,
//                       getGalleryImage: getGalleryImage10,
//                       removeImage: removeImage10),
//                 ],
//               ),
//             ),
//
//           ],
//         );
//       },
//     );
//
//   }
//
//   final ImagePicker picker = ImagePicker();
//   String image1Url = '';
//   XFile? image1;
//   // File? Image1File;
//   Future<void> getGalleryImage1() async {
//     image1 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image1 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile1 = File(image1!.path);
//         print(EditPostCubit.get(context)!.imageFile1);
//       });
//     } else {
//
//     }
//   }
//   void removeImage1() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile1 = null;
//
//     });
//   }
//
//   String image2Url = '';
//   XFile? image2;
//   // File? imageFile2;
//
//   Future<void> getGalleryImage2() async {
//     image2 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image2 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile2 = File(image2!.path);
//       });
//     } else {}
//   }
//   void removeImage2() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile2 = null;
//     });
//   }
//
//   ///cover
//   String ImageUrl3 = '';
//   XFile? image3;
//   // File? imageFile3;
//   Future<void> getGalleryImage3() async {
//     image3 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image3 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile3 = File(image3!.path);
//       });
//     } else {}
//   }
//   void removeImage3() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile3 = null;
//     });
//   }
//
//   ///trade
//   String imageUrl4 = '';
//   XFile? image4;
//   // File? imageFile4;
//   Future<void> getGalleryImage4() async {
//     image4 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image4 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile4 = File(image4!.path);
//       });
//     } else {}
//   }
//   void removeImage4() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile4 = null;
//     });
//   }
//
//
//   ///id
//   String imageUrl5 = '';
//   XFile? image5;
//   // File? imageFile5;
//   Future<void> getGalleryImage5() async {
//     image5 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image5 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile5 = File(image5!.path);
//       });
//     } else {}
//   }
//   void removeImage5() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile5 = null;
//     });
//   }
//
//   ///contract
//
//   String imageUrl6 = '';
//   XFile? image6;
//   // File? imageFile6;
//   Future<void> getGalleryImage6() async {
//     image6 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image6 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile6 = File(image6!.path);
//       });
//     } else {}
//   }
//   void removeImage6() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile6 = null;
//     });
//   }
//
//   ///receipt
//   String imageUrl7 = '';
//   XFile? image7;
//   // File? imageFile7;
//   Future<void> getGalleryImage7() async {
//     image7 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image7 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile7 = File(image7!.path);
//       });
//     } else {}
//   }
//   void removeImage7() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile7 = null;
//     });
//   }
//
//   ///subscription
//   String imageUrl8 = '';
//   XFile? image8;
//   // File? imageFile8;
//   Future<void> getGalleryImage8() async {
//     image8 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image8 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile8 = File(image8!.path);
//       });
//     } else {}
//   }
//   void removeImage8() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile8 = null;
//     });
//   }
//
//   String imageUrl9 = '';
//   XFile? image9;
//   // File? imageFile9;
//   Future<void> getGalleryImage9() async {
//     image9 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image9 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile9 = File(image9!.path);
//       });
//     } else {}
//   }
//   void removeImage9() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile9 = null;
//     });
//   }
//
//   ///receipt
//   String imageUrl10 = '';
//   XFile? image10;
//   File? imageFile10;
//   Future<void> getGalleryImage10() async {
//     image10 = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (image10 != null) {
//       setState(() {
//         EditPostCubit.get(context)!.imageFile10 = File(image10!.path);
//       });
//     } else {}
//   }
//   void removeImage10() {
//     setState(() {
//       EditPostCubit.get(context)!.imageFile10 = null;
//     });
//   }
//
//
// }