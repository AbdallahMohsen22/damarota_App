import 'dart:io';
import 'package:damarota_new/core/widgets/pick_image_item.dart';
import 'package:damarota_new/features/auth/register/cubit/register_subsc_cuibt.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/helpers/image_crop_helper.dart';
import '../../../../core/shared_constants.dart';
import '../../../../generated/l10n.dart';
import '../cubit/register_cubit.dart';

class SubscriberRegisterationHeaderBasicsImages extends StatefulWidget {
  const SubscriberRegisterationHeaderBasicsImages(
      {super.key, this.ishavelicence = false});

  final bool ishavelicence;

  @override
  State<SubscriberRegisterationHeaderBasicsImages> createState() =>
      _SubscriberRegisterationHeaderBasicsImagesState();
}

class _SubscriberRegisterationHeaderBasicsImagesState
    extends State<SubscriberRegisterationHeaderBasicsImages> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterSubsCubits, RegisterStates>(
        listener: (context, state) {
      // TODO: implement listener
    }, builder: (context, state) {
      var cubit = RegisterSubsCubits.get(context);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          height: 120.h,
          width: 400.w,
          child: Row(
            children: [
              // Logo Photo (always shown)
              PickImage(
                title: S.of(context).profileLogoPhoto,
                imageFile: cubit.profileImageFile,
                getGalleryImage: _showProfileImageSourceBottomSheet,
                removeImage: removeProfileImage,
              ),
              const Spacer(),

              // Cover Photo (always shown)
              PickImage(
                title: S.of(context).profileCoverPhoto,
                imageFile: cubit.coverImageFile,
                getGalleryImage: _showCoverImageSourceBottomSheet,
                removeImage: removeCoverImage,
              ),
              const Spacer(),

              // Conditional Image Based on subType
              if (subType == 'Owner')
                PickImage(
                  title: S.of(context).profileVerificationLabel,
                  imageFile: cubit.idImageFile,
                  getGalleryImage: _showIdImageSourceBottomSheet,
                  removeImage: removeIdImage,
                )
              else if (['Company', 'Showroom', 'Auction', 'Office']
                  .contains(subType))
                PickImage(
                  title: S.of(context).footerTradeLicense,
                  imageFile: cubit.ImageLicense,
                  getGalleryImage: _showTradeImageSourceBottomSheet,
                  removeImage: removeTradeImage,
                )
              else if (['Dealer', 'Broker', 'Trader', 'Owner']
                  .contains(subType)) ...[
                PickImage(
                  title: " ID / Passport /TR \n (optional for verification)",
                  imageFile: cubit.ImageLicense,
                  getGalleryImage: _showTradeImageSourceBottomSheet,
                  removeImage: removeTradeImage,
                ),
              ] else
                SizedBox.shrink(), // fallback if none match

              const Spacer(),
            ],
          ),
        ),
      );
    });
  }

  final ImagePicker picker = ImagePicker();
  String profileImageUrl = '';
  XFile? profileImage;
  File? profileImageFile;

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
          RegisterSubsCubits.get(context).profileImageFile = cropped;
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
          RegisterSubsCubits.get(context).profileImageFile = cropped;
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
          RegisterSubsCubits.get(context).coverImageFile = cropped;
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
          RegisterSubsCubits.get(context).coverImageFile = cropped;
        });
      }
    }
  }

  void removeProfileImage() {
    setState(() {
      RegisterSubsCubits.get(context).profileImageFile = null;
      context.read<RegisterSubsCubits>().profileImageFile = null;
    });
  }

  ///cover
  String coverImageUrl = '';
  XFile? coverImage;
  File? coverImageFile;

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
      RegisterSubsCubits.get(context).coverImageFile = null;
      // context.read<RegisterCubit>().imageCover = null;
    });
  }

  ///trade
  String tradeImageUrl = '';
  XFile? tradeImage;
  File? tradeImageFile;

  void _showTradeImageSourceBottomSheet() {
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
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryTradeImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraTradeImage();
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

  Future<void> getGalleryTradeImage() async {
    tradeImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (tradeImage != null) {
      setState(() {
        RegisterSubsCubits.get(context).ImageLicense = File(tradeImage!.path);
        print(RegisterSubsCubits.get(context).ImageLicense!.path);
        // context.read<RegisterCubit>().imageCover = File(coverImage!.path);
      });
    } else {}
  }

  Future<void> getCameraTradeImage() async {
    tradeImage = await picker.pickImage(
      source: ImageSource.camera,
    );
    if (tradeImage != null) {
      setState(() {
        RegisterSubsCubits.get(context).ImageLicense = File(tradeImage!.path);
        print(RegisterSubsCubits.get(context).ImageLicense!.path);
      });
    } else {}
  }

  void removeTradeImage() {
    setState(() {
      RegisterSubsCubits.get(context).ImageLicense = null;
      // context.read<RegisterCubit>().ImageLicense = null;
    });
  }

  ///id
  String idImageUrl = '';
  XFile? idImage;
  File? idImageFile;

  void _showIdImageSourceBottomSheet() {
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
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryIdImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraIdImage();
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

  Future<void> getGalleryIdImage() async {
    idImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (idImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        RegisterSubsCubits.get(context).idImageFile = File(idImage!.path);
        print(RegisterSubsCubits.get(context).idImageFile!.path);
      });
    } else {}
  }

  Future<void> getCameraIdImage() async {
    idImage = await picker.pickImage(
      source: ImageSource.camera,
    );
    if (idImage != null) {
      setState(() {
        RegisterSubsCubits.get(context).idImageFile = File(idImage!.path);
        print(RegisterSubsCubits.get(context).idImageFile!.path);
      });
    } else {}
  }

  void removeIdImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      RegisterSubsCubits.get(context).idImageFile = null;
    });
  }
}

class SubscriberRegisterationFooterBasicsImages extends StatefulWidget {
  const SubscriberRegisterationFooterBasicsImages({super.key});

  @override
  State<SubscriberRegisterationFooterBasicsImages> createState() =>
      _SubscriberRegisterationFooterBasicsImagesState();
}

class _SubscriberRegisterationFooterBasicsImagesState
    extends State<SubscriberRegisterationFooterBasicsImages> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterSubsCubits, RegisterStates>(
        listener: (context, state) {
      // TODO: implement listener
    }, builder: (context, state) {
      var cubit = RegisterSubsCubits.get(context);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const Spacer(),
          PickImage(
            title: S.of(context).footerContract,
            imageFile: cubit.ImageContract,
            getGalleryImage: getGallerycontractImage,
            removeImage: removecontractImage,
          ),
          const Spacer(),
          PickImage(
            title: S.of(context).footerReceipt,
            imageFile: cubit.ImageReceipt,
            getGalleryImage: getGalleryreceiptImage,
            removeImage: removereceiptImage,
          ),
          const Spacer(),
          PickImage(
            title: S.of(context).footerSubscriptionCopy,
            imageFile: subscriptionImageFile,
            getGalleryImage: getGallerysubscriptionImage,
            removeImage: removesubscriptionImage,
          ),
          const Spacer(),
        ],
      );
    });
  }

  ///contract
  final ImagePicker picker = ImagePicker();

  String contractImageUrl = '';
  XFile? contractImage;
  File? contractImageFile;

  Future<void> getGallerycontractImage() async {
    contractImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (contractImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        RegisterSubsCubits.get(context).ImageContract =
            File(contractImage!.path);
        print(RegisterSubsCubits.get(context).ImageContract!.path);
      });
    } else {}
  }

  void removecontractImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      RegisterSubsCubits.get(context).ImageContract = null;
    });
  }

  ///receipt
  String receiptImageUrl = '';
  XFile? receiptImage;
  File? receiptImageFile;

  Future<void> getGalleryreceiptImage() async {
    receiptImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (receiptImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        RegisterSubsCubits.get(context).ImageReceipt = File(receiptImage!.path);
        print(RegisterSubsCubits.get(context).ImageReceipt!.path);
      });
    } else {}
  }

  void removereceiptImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      RegisterSubsCubits.get(context).ImageReceipt = null;
    });
  }

  ///subscription
  String subscriptionImageUrl = '';
  XFile? subscriptionImage;
  File? subscriptionImageFile;

  Future<void> getGallerysubscriptionImage() async {
    subscriptionImage = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (subscriptionImage != null) {
      setState(() {
        subscriptionImageFile = File(subscriptionImage!.path);
      });
    } else {}
  }

  void removesubscriptionImage() {
    setState(() {
      subscriptionImageFile = null;
    });
  }
}
