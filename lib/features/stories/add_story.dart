import 'dart:io';

import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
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
import 'cuibt/stories_cuibt.dart';
import 'cuibt/stories_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class AddStoryDialogContent extends StatefulWidget {
  const AddStoryDialogContent({Key? key}) : super(key: key);

  @override
  State<AddStoryDialogContent> createState() => _AddStoryDialogContentState();
}

class _AddStoryDialogContentState extends State<AddStoryDialogContent> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker picker = ImagePicker();
  List<XFile> selectedImages = []; // ← تم التحويل إلى قائمة
  late StoriesCubit cubit;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    cubit = StoriesCubit.get(context)!;
  }

  void clearFields() {
    cubit.titleController.clear();
    cubit.storyFiles.clear();
    selectedImages.clear();
  }

  @override
  void dispose() {
    clearFields();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    StoriesCubit cubit = StoriesCubit.get(context)!;

    return BlocConsumer<StoriesCubit, StoriesState>(
      listener: (context, state) {
        if (state is GetSubCategoryIdLoading || state is AddStoriesLoading) {
          _showLoadingDialog(context);
        } else if (state is GetSubCategoryIdSuccess) {
          // ✅ Close loading dialog when subcategory fetch completes (success or not found)
          Navigator.of(context).pop(); // إغلاق مؤشر التحميل
        } else if (state is GetSubCategoryIdError) {
          Navigator.of(context).pop(); // إغلاق مؤشر التحميل
          Constants.showToast(msg: S.of(context).fetchCategoryFailed);
        } else if (state is AddStoriesSuccess) {
          Navigator.of(context).pop(); // إغلال اللودنج
          Constants.showToast(msg: S.of(context).addedSuccessfully);
          clearFields();

          Navigator.pop(context); // إغلاق الديالوج
          context.pushNamed(Routes.profileScreen);
        } else if (state is AddStoriesError) {
          Navigator.of(context).pop(); // إغلاق اللودنج
          Constants.showToast(msg: S.of(context).addErrorOccurred);
        }
        if (state is GetSubCategoryIdLoading || state is AddStoriesLoading) {
          isLoading = true;
        }
        if (state is AddStoriesSuccess ||
            state is AddStoriesError ||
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
                  /// Title Description - Centered
                  Center(
                    child: Column(
                      children: [
                        Text(
                          S.of(context).addStoryTitle,
                          style: TextStyles.font20BlackBold(context),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpace(8.h),
                        Text(
                          S.of(context).addStoryDescription,
                          style: TextStyles.font14GrayRegular(context),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpace(4.h),
                        Text(
                          S.of(context).maxImagesHint,
                          style: TextStyles.font10GrayRegular(context),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  verticalSpace(24.h),

                  /// Horizontal Scrollable Images Viewer
                  SizedBox(
                    height: 100.h,
                    child: selectedImages.isEmpty
                        ? Center(
                            child: GestureDetector(
                              onTap: _showImageSourceBottomSheet,
                              child: Container(
                                width: 100.w,
                                margin: EdgeInsets.all(8.r),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: ColorsManager.deepGold(context),
                                    width: 2.0,
                                  ),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, size: 32.r),
                                    Text(
                                      S.of(context).selectPhotosLabel,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              // زر الإضافة الثابت على اليسار
                              GestureDetector(
                                onTap: _showImageSourceBottomSheet,
                                child: Container(
                                  width: 100.w,
                                  margin: EdgeInsets.all(8.r),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: ColorsManager.deepGold(context),
                                      width: 2.0,
                                    ),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo, size: 32.r),
                                      Text(
                                        S.of(context).addMorePhotosLabel,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // قائمة الصور المختارة على اليمين
                              Expanded(
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: selectedImages.length,
                                  itemBuilder: (context, index) {
                                    return Stack(
                                      alignment: Alignment.topRight,
                                      children: [
                                        Container(
                                          width: 100.w,
                                          margin: EdgeInsets.all(8.r),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            image: DecorationImage(
                                              image: FileImage(
                                                File(
                                                  selectedImages[index].path,
                                                ),
                                              ),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => removeImage(index),
                                          icon: Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                            size: 20.r,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  verticalSpace(24.h),

                  /// بقية العناصر كما هي...
                  /// Title Label
                  Text(
                    S.of(context).fieldTitleLabel,
                    style: TextStyles.font15DarkBlueMedium(context),
                    textAlign: TextAlign.left,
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
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                if (selectedImages.isNotEmpty &&
                                    cubit.titleController.text.isNotEmpty) {
                                  final subCategoryIdd = await cubit
                                      .getSubCategoryId(
                                        profileBusinessCity ?? '',
                                        profileBusinessZone ?? '',
                                      );

                                  print(
                                    "subCategoryIdd..............$subCategoryIdd",
                                  );

                                  if (subCategoryIdd != null) {
                                    cubit.storyFiles = selectedImages
                                        .map((x) => File(x.path))
                                        .toList();
                                    setState(() {
                                      isLoading = true;
                                    });
                                    await cubit.addStories(subCategoryIdd);
                                  } else {
                                    Constants.showToast(
                                      msg: S.of(context).subCategoryNotFound,
                                    );
                                  }
                                } else {
                                  Constants.showToast(
                                    msg: S.of(context).selectImagesAndTitle,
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
                  await getGalleryImages();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraImage();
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

  Future<void> getGalleryImages() async {
    final images = await picker.pickMultiImage(); // ← اختيار عدة صور
    if (images.isNotEmpty) {
      setState(() {
        selectedImages.addAll(
          images.take(10 - selectedImages.length),
        ); // ← حد أقصى 10
      });
    }
  }

  Future<void> getCameraImage() async {
    final image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      // Check if we can add more images (max 10)
      if (selectedImages.length < 10) {
        setState(() {
          selectedImages.add(image);
        });
      } else {
        Constants.showToast(msg: S.of(context).maxImagesLimit);
      }
    }
  }

  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }
}
