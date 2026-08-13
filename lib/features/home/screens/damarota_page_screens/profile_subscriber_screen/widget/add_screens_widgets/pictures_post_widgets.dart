// import 'dart:io';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_state.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../../../../../../core/helpers/image_crop_helper.dart';
// import '../../../../../../../core/helpers/spacing.dart';
// import '../../../../../../../core/widgets/pick_image_container.dart';

// class AddPostsImages extends StatefulWidget {
//   const AddPostsImages({super.key});

//   @override
//   State<AddPostsImages> createState() => _AddPostsImagesState();
// }

// class _AddPostsImagesState extends State<AddPostsImages> {
//   final ImagePicker picker = ImagePicker();

//   @override
//   Widget build(BuildContext context) {
//     AddPostCubit cubit = AddPostCubit.get(context)!;
//     return BlocConsumer<AddPostCubit, AddPostState>(
//       listener: (context, state) {},
//       buildWhen: (previous, current) => previous != current,
//       builder: (context, state) {
//         return Column(
//           children: [
//             SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(
//                   cubit.imageFiles.length,
//                   (index) => Row(
//                     children: [
//                       PickImageContainer(
//                         imageFile: cubit.imageFiles[index],
//                         getGalleryImage: () =>
//                             _showImageSourceBottomSheet(index),
//                         removeImage: () => removeImage(index),
//                       ),
//                       if (index != cubit.imageFiles.length - 1)
//                         horizontalSpace(5),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showImageSourceBottomSheet(int index) {
//     showModalBottomSheet(
//       context: context,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
//       ),
//       builder: (BuildContext context) {
//         return SafeArea(
//           child: Wrap(
//             children: [
//               ListTile(
//                 leading: Icon(Icons.photo_library),
//                 title: Text('Choose from Gallery'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await getGalleryImage(index);
//                 },
//               ),
//               ListTile(
//                 leading: Icon(Icons.camera_alt),
//                 title: Text('Take from Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await getCameraImage(index);
//                 },
//               ),
//               ListTile(
//                 leading: Icon(Icons.cancel),
//                 title: Text('Cancel'),
//                 onTap: () {
//                   Navigator.of(context).pop();
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Future<void> getGalleryImage(int index) async {
//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       final cropped =
//           await ImageCropHelper.cropPostImage(context, File(pickedFile.path));
//       if (cropped != null) {
//         setState(() {
//           AddPostCubit.get(context)!.imageFiles[index] = cropped;
//         });
//       }
//     }
//   }

//   Future<void> getCameraImage(int index) async {
//     final pickedFile = await picker.pickImage(source: ImageSource.camera);
//     if (pickedFile != null) {
//       final cropped =
//           await ImageCropHelper.cropPostImage(context, File(pickedFile.path));
//       if (cropped != null) {
//         setState(() {
//           AddPostCubit.get(context)!.imageFiles[index] = cropped;
//         });
//       }
//     }
//   }

//   void removeImage(int index) {
//     setState(() {
//       AddPostCubit.get(context)!.imageFiles[index] = null;
//     });
//   }
// }

import 'dart:io';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_cubit.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_subscriber_screen/add_screen/cubit/add_post_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../../core/helpers/spacing.dart';
import '../../../../../../../core/widgets/pick_image_container.dart';

class AddPostsImages extends StatefulWidget {
  const AddPostsImages({super.key});

  @override
  State<AddPostsImages> createState() => _AddPostsImagesState();
}

class _AddPostsImagesState extends State<AddPostsImages> {
  final ImagePicker picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    AddPostCubit cubit = AddPostCubit.get(context)!;
    return BlocConsumer<AddPostCubit, AddPostState>(
      listener: (context, state) {},
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return Column(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  cubit.imageFiles.length,
                  (index) => Row(
                    children: [
                      PickImageContainer(
                        imageFile: cubit.imageFiles[index],
                        getGalleryImage: () =>
                            _showImageSourceBottomSheet(index),
                        removeImage: () => removeImage(index),
                      ),
                      if (index != cubit.imageFiles.length - 1)
                        horizontalSpace(5),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showImageSourceBottomSheet(int index) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryImage(index);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take from Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraImage(index);
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text('Cancel'),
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

  // ✅ CHANGED: cropping removed — picked file is used as-is.
  Future<void> getGalleryImage(int index) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        AddPostCubit.get(context)!.imageFiles[index] = File(pickedFile.path);
      });
    }
  }

  // ✅ CHANGED: cropping removed — picked file is used as-is.
  Future<void> getCameraImage(int index) async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        AddPostCubit.get(context)!.imageFiles[index] = File(pickedFile.path);
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      AddPostCubit.get(context)!.imageFiles[index] = null;
    });
  }
}
