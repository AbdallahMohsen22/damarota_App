// import 'dart:io';
// import 'package:damarota_new/core/networking/api_constants.dart';
// import 'package:damarota_new/core/widgets/pick_image_item.dart';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
// import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_cubit/update_profile_cubit.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';

// class ProfileBasicsImages extends StatefulWidget {
//   final UserProfile? userProfile;
//   const ProfileBasicsImages({super.key, this.userProfile});

//   @override
//   State<ProfileBasicsImages> createState() => _ProfileBasicsImagesState();
// }

// class _ProfileBasicsImagesState extends State<ProfileBasicsImages> {
//   bool isLogoRemoved = false;
//   bool isCoverRemoved = false;

//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<ProfileCubit, ProfileState>(
//       listener: (context, state) {},
//       buildWhen: (previous, current) => previous != current,
//       builder: (context, state) {
//         var profileCubit = ProfileCubit.get(context);
//         return Column(
//           children: [
//             Row(
//               children: [
//                 const Spacer(),
//                 // Show new image if picked, otherwise show original, otherwise show PickImage
//                 profileCubit!.profileImageFile != null
//                     ? PickImage(
//                         title: 'Profile Image',
//                         imageFile: profileCubit.profileImageFile,
//                         getGalleryImage: _showProfileImageSourceBottomSheet,
//                         removeImage: removeProfileImage,
//                       )
//                     : (widget.userProfile?.imageLogo != null && !isLogoRemoved)
//                         ? _buildProfileImageWidget(
//                             imageUrl:
//                                 "${ApiConstants.imageApi}${widget.userProfile?.imageLogo}",
//                             title: 'Profile Image',
//                             onRemove: () {
//                               setState(() {
//                                 isLogoRemoved = true;
//                                 removeProfileImage();
//                               });
//                             },
//                             onPick: _showProfileImageSourceBottomSheet,
//                             context: context,
//                           )
//                         : PickImage(
//                             title: 'Profile Image',
//                             imageFile: profileCubit.profileImageFile,
//                             getGalleryImage: _showProfileImageSourceBottomSheet,
//                             removeImage: removeProfileImage,
//                           ),
//                 const Spacer(),
//                 // Show new image if picked, otherwise show original, otherwise show PickImage
//                 profileCubit.coverImageFile != null
//                     ? PickImage(
//                         title: 'Cover Image',
//                         imageFile: profileCubit.coverImageFile,
//                         getGalleryImage: _showCoverImageSourceBottomSheet,
//                         removeImage: removeCoverImage,
//                       )
//                     : (widget.userProfile?.imageCover != null &&
//                             !isCoverRemoved)
//                         ? _buildProfileImageWidget(
//                             imageUrl:
//                                 "${ApiConstants.imageApi}${widget.userProfile?.imageCover}",
//                             title: 'Cover Image',
//                             onRemove: () {
//                               setState(() {
//                                 isCoverRemoved = true;
//                                 removeCoverImage();
//                               });
//                             },
//                             onPick: _showCoverImageSourceBottomSheet,
//                             context: context,
//                           )
//                         : PickImage(
//                             title: 'Cover Image',
//                             imageFile: profileCubit.coverImageFile,
//                             getGalleryImage: _showCoverImageSourceBottomSheet,
//                             removeImage: removeCoverImage,
//                           ),
//                 // const Spacer(),
//                 // PickImage(
//                 //   title: 'Id Image',
//                 //   imageFile: profileCubit.idImageFile,
//                 //   getGalleryImage: getGalleryIdImage,
//                 //   removeImage: removeIdImage,
//                 // ),
//                 const Spacer(),
//               ],
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildProfileImageWidget({
//     required String imageUrl,
//     required String title,
//     required VoidCallback onRemove,
//     required VoidCallback onPick,
//     required BuildContext context,
//   }) {
//     // التحقق من أن الرابط ليس "No Image"
//     ImageProvider<Object> getImageProvider() {
//       if (imageUrl == 'No Image' || imageUrl.contains('No Image')) {
//         return const AssetImage(
//             'assets/images/no_image.png'); // استخدم صورة افتراضية
//       }
//       return NetworkImage(imageUrl);
//     }

//     void _showFullImage(String imageUrl) {
//       showDialog(
//         context: context,
//         builder: (BuildContext context) {
//           return Dialog(
//             backgroundColor: Colors.transparent,
//             child: Stack(
//               children: [
//                 Center(
//                   child: InteractiveViewer(
//                     child: Image(
//                       image: getImageProvider(),
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   top: 10,
//                   right: 10,
//                   child: IconButton(
//                     icon: Icon(Icons.close, color: Colors.white),
//                     onPressed: () => Navigator.of(context).pop(),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//     }

//     return Column(
//       children: [
//         Stack(
//           alignment: AlignmentDirectional.bottomEnd,
//           children: [
//             GestureDetector(
//               onTap: () => _showFullImage(imageUrl),
//               child: Container(
//                 width: 100.w,
//                 height: 100.h,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8.r),
//                   border: Border.all(color: Colors.grey.shade300),
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8.r),
//                   child: Image(
//                     image: getImageProvider(),
//                     fit: BoxFit.cover,
//                     errorBuilder: (context, error, stackTrace) {
//                       return Container(
//                         color: Colors.grey.shade200,
//                         child: Icon(Icons.image_not_supported),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 0,
//               right: 0,
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   SizedBox(width: 4),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.grey,
//                       shape: BoxShape.circle,
//                     ),
//                     child: IconButton(
//                       icon: Icon(Icons.edit, color: Colors.white, size: 18),
//                       onPressed: onPick,
//                       padding: EdgeInsets.all(4),
//                       constraints: BoxConstraints(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 8.h),
//         Text(
//           title,
//           style: TextStyle(fontSize: 12.sp),
//         ),
//       ],
//     );
//   }

//   final ImagePicker picker = ImagePicker();
//   String profileImageUrl = '';
//   XFile? profileImage;

//   void _showProfileImageSourceBottomSheet() {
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
//                   await getGalleryProfileImage();
//                 },
//               ),
//               ListTile(
//                 leading: Icon(Icons.camera_alt),
//                 title: Text('Take from Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await getCameraProfileImage();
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

//   Future<void> getGalleryProfileImage() async {
//     profileImage = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (profileImage != null) {
//       setState(() {
//         ProfileCubit.get(context)!.profileImageFile = File(profileImage!.path);
//         isLogoRemoved = false; // Reset removed flag when new image is picked
//         //context.read<RegisterCubit>().imageProfile = File(profileImage!.path);
//         print(ProfileCubit.get(context)!.profileImageFile!.path);
//       });
//     } else {}
//   }

//   Future<void> getCameraProfileImage() async {
//     profileImage = await picker.pickImage(
//       source: ImageSource.camera,
//     );
//     if (profileImage != null) {
//       setState(() {
//         ProfileCubit.get(context)!.profileImageFile = File(profileImage!.path);
//         isLogoRemoved = false; // Reset removed flag when new image is picked
//       });
//     } else {}
//   }

//   void removeProfileImage() {
//     setState(() {
//       ProfileCubit.get(context)!.profileImageFile = null;
//       ProfileCubit.get(context)!.originalImageLogo = null;
//       // context.read<ProfileCubit>().imageProfile = null;
//     });
//   }

//   ///cover
//   String coverImageUrl = '';
//   XFile? coverImage;

//   void _showCoverImageSourceBottomSheet() {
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
//                   await getGalleryCoverImage();
//                 },
//               ),
//               ListTile(
//                 leading: Icon(Icons.camera_alt),
//                 title: Text('Take from Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await getCameraCoverImage();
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

//   Future<void> getGalleryCoverImage() async {
//     coverImage = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (coverImage != null) {
//       setState(() {
//         ProfileCubit.get(context)!.coverImageFile = File(coverImage!.path);
//         isCoverRemoved = false; // Reset removed flag when new image is picked
//         print(ProfileCubit.get(context)!.coverImageFile!.path);
//         // context.read<RegisterCubit>().imageCover = File(coverImage!.path);
//       });
//     } else {}
//   }

//   Future<void> getCameraCoverImage() async {
//     coverImage = await picker.pickImage(
//       source: ImageSource.camera,
//     );
//     if (coverImage != null) {
//       setState(() {
//         ProfileCubit.get(context)!.coverImageFile = File(coverImage!.path);
//         isCoverRemoved = false; // Reset removed flag when new image is picked
//         print(ProfileCubit.get(context)!.coverImageFile!.path);
//       });
//     } else {}
//   }

//   void removeCoverImage() {
//     setState(() {
//       ProfileCubit.get(context)!.coverImageFile = null;
//       ProfileCubit.get(context)!.originalImageCover = null;
//       // context.read<RegisterCubit>().imageCover = null;
//     });
//   }

//   ///id
//   String idImageUrl = '';
//   XFile? idImage;

//   Future<void> getGalleryIdImage() async {
//     idImage = await picker.pickImage(
//       source: ImageSource.gallery,
//     );
//     if (idImage != null) {
//       setState(() {
//         // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
//         ProfileCubit.get(context)!.idImageFile = File(idImage!.path);
//         print(ProfileCubit.get(context)!.idImageFile!.path);
//       });
//     } else {}
//   }

//   void removeIdImage() {
//     setState(() {
//       // context.read<RegisterCubit>().imageLicense = null;
//       ProfileCubit.get(context)!.idImageFile = null;
//     });
//   }
// }

import 'dart:io';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/widgets/pick_image_item.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/profile_follower_screen/update_profile_cubit/update_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class ProfileBasicsImages extends StatefulWidget {
  final UserProfile? userProfile;
  const ProfileBasicsImages({super.key, this.userProfile});

  @override
  State<ProfileBasicsImages> createState() => _ProfileBasicsImagesState();
}

class _ProfileBasicsImagesState extends State<ProfileBasicsImages> {
  bool isLogoRemoved = false;
  bool isCoverRemoved = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {},
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        var profileCubit = ProfileCubit.get(context);
        return Column(
          children: [
            Row(
              children: [
                const Spacer(),
                profileCubit!.profileImageFile != null
                    ? PickImage(
                        title: 'Profile Image',
                        imageFile: profileCubit.profileImageFile,
                        getGalleryImage: _showProfileImageSourceBottomSheet,
                        removeImage: removeProfileImage,
                      )
                    : (widget.userProfile?.imageLogo != null && !isLogoRemoved)
                    ? _buildProfileImageWidget(
                        imageUrl:
                            "${ApiConstants.imageApi}${widget.userProfile?.imageLogo}",
                        title: 'Profile Image',
                        onRemove: () {
                          setState(() {
                            isLogoRemoved = true;
                            removeProfileImage();
                          });
                        },
                        onPick: _showProfileImageSourceBottomSheet,
                        context: context,
                      )
                    : PickImage(
                        title: 'Profile Image',
                        imageFile: profileCubit.profileImageFile,
                        getGalleryImage: _showProfileImageSourceBottomSheet,
                        removeImage: removeProfileImage,
                      ),
                const Spacer(),
                profileCubit.coverImageFile != null
                    ? PickImage(
                        title: 'Cover Image',
                        imageFile: profileCubit.coverImageFile,
                        getGalleryImage: _showCoverImageSourceBottomSheet,
                        removeImage: removeCoverImage,
                      )
                    : (widget.userProfile?.imageCover != null &&
                          !isCoverRemoved)
                    ? _buildProfileImageWidget(
                        imageUrl:
                            "${ApiConstants.imageApi}${widget.userProfile?.imageCover}",
                        title: 'Cover Image',
                        onRemove: () {
                          setState(() {
                            isCoverRemoved = true;
                            removeCoverImage();
                          });
                        },
                        onPick: _showCoverImageSourceBottomSheet,
                        context: context,
                      )
                    : PickImage(
                        title: 'Cover Image',
                        imageFile: profileCubit.coverImageFile,
                        getGalleryImage: _showCoverImageSourceBottomSheet,
                        removeImage: removeCoverImage,
                      ),
                const Spacer(),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileImageWidget({
    required String imageUrl,
    required String title,
    required VoidCallback onRemove,
    required VoidCallback onPick,
    required BuildContext context,
  }) {
    ImageProvider<Object> getImageProvider() {
      if (imageUrl == 'No Image' || imageUrl.contains('No Image')) {
        return const AssetImage('assets/images/no_image.png');
      }
      return NetworkImage(imageUrl);
    }

    void _showFullImage(String imageUrl) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    child: Image(
                      image: getImageProvider(),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Column(
      children: [
        Stack(
          alignment: AlignmentDirectional.bottomEnd,
          children: [
            GestureDetector(
              onTap: () => _showFullImage(imageUrl),
              child: Container(
                width: 100.w,
                height: 100.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image(
                    image: getImageProvider(),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.image_not_supported),
                      );
                    },
                  ),
                ),
              ),
            ),
            // FIX: edit icon/button was reported too small (18px icon inside
            // a tight circle) — bumped icon + tap target + circle size so
            // it's easier to see and tap.
            Positioned(
              bottom: -2,
              right: -2,
              child: Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: IconButton(
                  icon: Icon(Icons.edit, color: Colors.white, size: 18.sp),
                  onPressed: onPick,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                  iconSize: 18.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(title, style: TextStyle(fontSize: 12.sp)),
      ],
    );
  }

  final ImagePicker picker = ImagePicker();
  String profileImageUrl = '';
  XFile? profileImage;

  void _showProfileImageSourceBottomSheet() {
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
                  await getGalleryProfileImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take from Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraProfileImage();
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

  Future<void> getGalleryProfileImage() async {
    profileImage = await picker.pickImage(source: ImageSource.gallery);
    if (profileImage != null) {
      setState(() {
        ProfileCubit.get(context)!.profileImageFile = File(profileImage!.path);
        isLogoRemoved = false;
        print(ProfileCubit.get(context)!.profileImageFile!.path);
      });
    } else {}
  }

  Future<void> getCameraProfileImage() async {
    profileImage = await picker.pickImage(source: ImageSource.camera);
    if (profileImage != null) {
      setState(() {
        ProfileCubit.get(context)!.profileImageFile = File(profileImage!.path);
        isLogoRemoved = false;
      });
    } else {}
  }

  void removeProfileImage() {
    setState(() {
      ProfileCubit.get(context)!.profileImageFile = null;
      ProfileCubit.get(context)!.originalImageLogo = null;
    });
  }

  String coverImageUrl = '';
  XFile? coverImage;

  void _showCoverImageSourceBottomSheet() {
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
                  await getGalleryCoverImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take from Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraCoverImage();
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

  Future<void> getGalleryCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.gallery);
    if (coverImage != null) {
      setState(() {
        ProfileCubit.get(context)!.coverImageFile = File(coverImage!.path);
        isCoverRemoved = false;
        print(ProfileCubit.get(context)!.coverImageFile!.path);
      });
    } else {}
  }

  Future<void> getCameraCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.camera);
    if (coverImage != null) {
      setState(() {
        ProfileCubit.get(context)!.coverImageFile = File(coverImage!.path);
        isCoverRemoved = false;
        print(ProfileCubit.get(context)!.coverImageFile!.path);
      });
    } else {}
  }

  void removeCoverImage() {
    setState(() {
      ProfileCubit.get(context)!.coverImageFile = null;
      ProfileCubit.get(context)!.originalImageCover = null;
    });
  }

  String idImageUrl = '';
  XFile? idImage;

  Future<void> getGalleryIdImage() async {
    idImage = await picker.pickImage(source: ImageSource.gallery);
    if (idImage != null) {
      setState(() {
        ProfileCubit.get(context)!.idImageFile = File(idImage!.path);
        print(ProfileCubit.get(context)!.idImageFile!.path);
      });
    } else {}
  }

  void removeIdImage() {
    setState(() {
      ProfileCubit.get(context)!.idImageFile = null;
    });
  }
}
