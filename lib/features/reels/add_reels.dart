import 'dart:io';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
import 'package:damarota_new/features/reels/cuibt/reels_cuibt.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/helpers/spacing.dart';
import '../../core/routing/routes.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/app_text_form_field.dart';
import '../../core/widgets/pick_image_container.dart';
import 'cuibt/reels_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class AddReelDialogContent extends StatefulWidget {
  const AddReelDialogContent({Key? key}) : super(key: key);

  @override
  State<AddReelDialogContent> createState() => _AddReelDialogContentState();
}

class _AddReelDialogContentState extends State<AddReelDialogContent> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker picker = ImagePicker();
  XFile? image1;
  XFile? video1;
  late ReelsCubit cubit;
  bool isLoading = false;

  void clearFields() {
    cubit.titleController.clear();
    cubit.storyFile = null;
    cubit.videoFile = null;
    image1 = null;
    video1 = null;
  }

  @override
  void initState() {
    super.initState();
    cubit = ReelsCubit.get(context)!;
  }

  @override
  void dispose() {
    clearFields();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ReelsCubit cubit = ReelsCubit.get(context)!;

    return BlocConsumer<ReelsCubit, ReelsState>(
      listener: (context, state) {
        if (state is GetSubCategoryIdLoading || state is AddReelsLoading) {
          _showLoadingDialog(context);
        } else if (state is GetSubCategoryIdSuccess) {
          // ✅ Close loading dialog when subcategory fetch completes (success or not found)
          Navigator.of(context).pop(); // إغلاق مؤشر التحميل
        } else if (state is GetSubCategoryIdError) {
          Navigator.of(context).pop(); // إغلاق مؤشر التحميل
          Constants.showToast(msg: S.of(context).fetchCategoryFailed);
        } else if (state is AddReelsSuccess) {
          Navigator.of(context).pop(); // إغلاق اللودنج
          Constants.showToast(msg: S.of(context).addedSuccessfully);
          // إعادة تعيين الحقول
          clearFields();

          Navigator.pop(context); // إغلاق الديالوج
          context.pushNamed(Routes.profileScreen);
        } else if (state is AddReelsError) {
          Navigator.of(context).pop(); // إغلاق اللودنج
          Constants.showToast(msg: S.of(context).addErrorOccurred);
        }
        if (state is GetSubCategoryIdLoading || state is AddReelsLoading) {
          isLoading = true;
        }
        if (state is AddReelsSuccess ||
            state is AddReelsError ||
            state is GetSubCategoryIdError) {
          isLoading = false;
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 30.h,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Title Description
                  Center(
                    child: Column(
                      children: [
                        Text(
                          S.of(context).addReelTitle,
                          style: TextStyles.font20BlackBold(context),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpace(8.h),
                        Text(
                          S.of(context).addReelDescription,
                          style: TextStyles.font14GrayRegular(context),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpace(4.h),
                        Text(
                          S.of(context).videoDurationHint,
                          style: TextStyles.font10GrayRegular(context),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  verticalSpace(24.h),

                  /// Media Picker Container with Shadow
                  PickImageContainer(
                    imageFile: cubit.storyFile,
                    videoFile: cubit.videoFile,
                    getGalleryImage: _showImageSourceBottomSheet,
                    getGalleryVideo: _showVideoSourceBottomSheet,
                    removeImage: removeImage1,
                    removeVideo: removeVideo1,
                    isVideo: true,
                  ),
                  verticalSpace(24.h),

                  /// Title Label
                  Text(
                    S.of(context).fieldTitleLabel,
                    style: TextStyles.font15DarkBlueMedium(context),
                  ),
                  verticalSpace(10.h),

                  /// Title Field
                  AppTextFormField(
                    hintText: S.of(context).enterTitleHint,
                    keyboardType: TextInputType.text,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return S.of(context).titleValidationError;
                      }
                      return null;
                    },
                    controller: cubit.titleController,
                  ),
                  verticalSpace(30.h),

                  /// Confirm Button (Centered)
                  Center(
                    child: Row(
                      children: [
                        Expanded(
                          child: AppTextButton(
                            backgroundColor: ColorsManager.deepGold(context),
                            buttonText: S.of(context).confirmButton,
                            textStyle: TextStyles.font11WhiteBold(context),
                            isLoading: isLoading,
                            colorIndicator: Colors.white,
                            // onPressed: () async {
                            //   if (formKey.currentState!.validate()) {
                            //     if ((cubit.storyFile != null ||
                            //             cubit.videoFile != null) &&
                            //         cubit.titleController.text.isNotEmpty) {
                            //       final subCategoryIdd = await cubit
                            //           .getSubCategoryId(
                            //             profileBusinessCity ?? '',
                            //             profileBusinessZone ?? '',
                            //           );

                            //       print(
                            //         "subCategoryIdd..............$subCategoryIdd",
                            //       );

                            //       await cubit.addReels(1);
                            //     } else {
                            //       Constants.showToast(
                            //         msg: S.of(context).selectMediaAndTitle,
                            //       );
                            //     }
                            //   }
                            // },
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                if ((cubit.storyFile != null ||
                                        cubit.videoFile != null) &&
                                    cubit.titleController.text.isNotEmpty) {
                                  final subCategoryIdd = await cubit
                                      .getSubCategoryId(
                                        profileBusinessCity ?? '',
                                        profileBusinessZone ?? '',
                                      );

                                  if (subCategoryIdd != null) {
                                    await cubit.addReels(subCategoryIdd);
                                  } else {
                                    Constants.showToast(
                                      msg: S.of(context).subCategoryNotFound,
                                    );
                                  }
                                } else {
                                  Constants.showToast(
                                    msg: S.of(context).selectMediaAndTitle,
                                  );
                                }
                              }
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        AskDamarotaButton(
                          phoneNumber: '971525081585',
                          title: 'damarota',
                        ),
                      ],
                    ),
                  ),

                  verticalSpace(30.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          color: ColorsManager.deepGold(context),
        ),
      ),
    );
  }

  void _showImageSourceBottomSheet() {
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
                  await getGalleryImage1();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraImage1();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancelAction),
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

  void _showVideoSourceBottomSheet() {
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
                leading: Icon(Icons.video_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryVideo1();
                },
              ),
              ListTile(
                leading: Icon(Icons.videocam),
                title: Text(S.of(context).recordFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraVideo1();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancelAction),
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

  Future<void> getGalleryImage1() async {
    image1 = await picker.pickImage(source: ImageSource.gallery);
    if (image1 != null) {
      final file = File(image1!.path);
      final sizeInBytes = await file.length();

      // تحديد الحد الأقصى لحجم الصورة (مثلاً 10 ميجا بايت)
      final maxImageSize = 10 * 1024 * 1024; // 10 MB

      if (sizeInBytes <= maxImageSize) {
        setState(() {
          ReelsCubit.get(context)!.storyFile = file;
          print(
            "Selected file path: ${ReelsCubit.get(context)!.storyFile!.path}",
          );
        });
      } else {
        Constants.showToast(msg: S.of(context).imageTooLargeError);
      }
    } else {
      print("No file selected.");
    }
  }

  Future<void> getCameraImage1() async {
    image1 = await picker.pickImage(source: ImageSource.camera);
    if (image1 != null) {
      final file = File(image1!.path);
      final sizeInBytes = await file.length();

      // تحديد الحد الأقصى لحجم الصورة (مثلاً 10 ميجا بايت)
      final maxImageSize = 10 * 1024 * 1024; // 10 MB

      if (sizeInBytes <= maxImageSize) {
        setState(() {
          ReelsCubit.get(context)!.storyFile = file;
          print(
            "Selected file path: ${ReelsCubit.get(context)!.storyFile!.path}",
          );
        });
      } else {
        Constants.showToast(msg: S.of(context).imageTooLargeError);
      }
    } else {
      print("No file selected.");
    }
  }

  Future<void> getGalleryVideo1() async {
    video1 = await picker.pickVideo(source: ImageSource.gallery);
    if (video1 != null) {
      final file = File(video1!.path);
      final sizeInBytes = await file.length();

      // تحديد الحد الأقصى لحجم الفيديو (مثلاً 50 ميجا بايت)
      final maxVideoSize = 50 * 1024 * 1024; // 50 MB

      if (sizeInBytes <= maxVideoSize) {
        setState(() {
          ReelsCubit.get(context)!.videoFile = file;
          print(
            "Selected video path: ${ReelsCubit.get(context)!.videoFile!.path}",
          );
        });
      } else {
        Constants.showToast(msg: S.of(context).videoTooLargeError);
      }
    } else {
      print("No video selected.");
    }
  }

  Future<void> getCameraVideo1() async {
    video1 = await picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 30), // 👈 ده المهم
    );

    if (video1 != null) {
      final file = File(video1!.path);
      final sizeInBytes = await file.length();

      final maxVideoSize = 50 * 1024 * 1024;

      if (sizeInBytes <= maxVideoSize) {
        setState(() {
          ReelsCubit.get(context)!.videoFile = file;
        });
      } else {
        Constants.showToast(msg: S.of(context).videoTooLargeError);
      }
    }
  }

  void removeImage1() {
    setState(() {
      ReelsCubit.get(context)!.storyFile = null;
    });
  }

  void removeVideo1() {
    setState(() {
      ReelsCubit.get(context)!.videoFile = null;
    });
  }
}
