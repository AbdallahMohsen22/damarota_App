import 'dart:io';
import 'package:damarota_new/core/widgets/pick_image_item.dart';
import 'package:damarota_new/features/auth/cubit/register_cubit.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/helpers/image_crop_helper.dart';
import '../../../../generated/l10n.dart';

class FollowerRegisterationBasicsImages extends StatefulWidget {
  const FollowerRegisterationBasicsImages({super.key});

  @override
  State<FollowerRegisterationBasicsImages> createState() =>
      _FollowerRegisterationBasicsImagesState();
}

class _FollowerRegisterationBasicsImagesState
    extends State<FollowerRegisterationBasicsImages> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubits, RegisterStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        var cubit = RegisterCubits.get(context);
        return Column(
          children: [
            Row(
              children: [
                const Spacer(),
                PickImage(
                  title: S.of(context).registerProfileImage,
                  imageFile: cubit.profileImageFile,
                  getGalleryImage: _showProfileImageSourceBottomSheet,
                  removeImage: removeProfileImage,
                ),
                const Spacer(),
                PickImage(
                  title: S.of(context).registerCoverImage,
                  imageFile: cubit.coverImageFile,
                  getGalleryImage: _showCoverImageSourceBottomSheet,
                  removeImage: removeCoverImage,
                ),
                const Spacer(),
                // PickImage(
                //   title: 'Id Image',
                //   imageFile: cubit.idImageFile,
                //     getGalleryImage: getGalleryIdImage,
                //     removeImage: removeIdImage,
                //     ),
                const Spacer(),
              ],
            ),
          ],
        );
      },
    );
  }

  final ImagePicker picker = ImagePicker();
  String profileImageUrl = '';
  XFile? profileImage;

  void _showProfileImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      // ✅ FIX: Theme-aware modal background
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryProfileImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraProfileImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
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
      final cropped =
          await ImageCropHelper.cropProfile(context, File(profileImage!.path));
      if (cropped != null) {
        setState(() {
          RegisterCubits.get(context).profileImageFile = cropped;
        });
      }
    }
  }

  Future<void> getCameraProfileImage() async {
    profileImage = await picker.pickImage(source: ImageSource.camera);
    if (profileImage != null) {
      final cropped =
          await ImageCropHelper.cropProfile(context, File(profileImage!.path));
      if (cropped != null) {
        setState(() {
          RegisterCubits.get(context).profileImageFile = cropped;
        });
      }
    }
  }

  Future<void> getGalleryCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.gallery);
    if (coverImage != null) {
      final cropped =
          await ImageCropHelper.cropCover(context, File(coverImage!.path));
      if (cropped != null) {
        setState(() {
          RegisterCubits.get(context).coverImageFile = cropped;
        });
      }
    }
  }

  Future<void> getCameraCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.camera);
    if (coverImage != null) {
      final cropped =
          await ImageCropHelper.cropCover(context, File(coverImage!.path));
      if (cropped != null) {
        setState(() {
          RegisterCubits.get(context).coverImageFile = cropped;
        });
      }
    }
  }

  void removeProfileImage() {
    setState(() {
      RegisterCubits.get(context).profileImageFile = null;
      context.read<RegisterCubit>().imageProfile = null;
    });
  }

  ///cover
  String coverImageUrl = '';
  XFile? coverImage;

  void _showCoverImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      // ✅ FIX: Theme-aware modal background
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryCoverImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraCoverImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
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

  void removeCoverImage() {
    setState(() {
      RegisterCubits.get(context).coverImageFile = null;
      // context.read<RegisterCubit>().imageCover = null;
    });
  }

  ///id
  String idImageUrl = '';
  XFile? idImage;

  Future<void> getGalleryIdImage() async {
    idImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (idImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        RegisterCubits.get(context).idImageFile = File(idImage!.path);
        print(RegisterCubits.get(context).idImageFile!.path);
      });
    } else {}
  }

  void removeIdImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      RegisterCubits.get(context).idImageFile = null;
    });
  }
}
