import 'dart:io';
import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/widgets/ask_damarota_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

// Core imports
import '../../core/helpers/spacing.dart';
import '../../core/routing/routes.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/app_text_form_field.dart';
import '../../core/widgets/pick_image_container.dart';

import 'cuibt/stories_cuibt.dart';
import 'cuibt/stories_state.dart';

class EditStoryDialogContent extends StatefulWidget {
  final int storyId;
  final String initialTitle;
  final String? initialGate;
  final String? initialCondition;
  final List<String> initialImagePaths;

  const EditStoryDialogContent({
    Key? key,
    required this.storyId,
    required this.initialTitle,
    this.initialGate,
    this.initialCondition,
    this.initialImagePaths = const [],
  }) : super(key: key);

  @override
  State<EditStoryDialogContent> createState() => _EditStoryDialogContentState();
}

class _EditStoryDialogContentState extends State<EditStoryDialogContent> {
  late TextEditingController titleController;
  String? selectedGate;
  String? selectedCondition;
  final ImagePicker picker = ImagePicker();
  List<File> storyFiles = [];
  List<String> deletedImagePaths = [];
  bool isLoadingImages = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.initialTitle);
    selectedGate = widget.initialGate ?? 'Sell';
    selectedCondition = widget.initialCondition ?? 'New';
    deletedImagePaths.clear();
  }

  // Future<void> getGalleryImages() async {
  //   final images = await picker.pickMultiImage(); // اختيار عدة صور
  //   if (images.isNotEmpty) {
  //     setState(() {
  //       storyFiles.addAll(images.map((x) => File(x.path)).toList());
  //     });
  //   }
  // }

  Future<void> getGalleryImages() async {
    setState(() {
      isLoadingImages = true; // بداية التحميل
    });

    try {
      final images = await picker.pickMultiImage();

      if (images != null && images.isNotEmpty) {
        setState(() {
          storyFiles.addAll(images.map((x) => File(x.path)).toList());
        });
      }
    } catch (e) {
      // ممكن تعرض رسالة خطأ لو تريد
    } finally {
      setState(() {
        isLoadingImages = false; // انتهاء التحميل
      });
    }
  }

  void removeImage(int index) {
    setState(() {
      storyFiles.removeAt(index);
    });
  }

  void _showDeleteDialog(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this image?"),
        actions: [
          TextButton(
              onPressed: Navigator.of(context).pop,
              child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() {
                deletedImagePaths.add(imagePath); // سيتم إرسالها إلى الخادم
              });
              Navigator.of(context).pop();
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // void _submitEdit(BuildContext context) {
  //   final cubit = StoriesCubit.get(context)!;
  //
  //   cubit.editStory(
  //     storyId: widget.storyId,
  //     title: titleController.text,
  //     gate: selectedGate,
  //     condition: selectedCondition,
  //     newFiles: storyFiles,
  //     deletedPaths: deletedImagePaths,
  //   );
  // }
  void _submitEdit(BuildContext context) {
    // الحصول على الكيوبت
    final cubit = StoriesCubit.get(context)!;

    // تحديد عدد الصور المتبقية بعد الحذف + الصور الجديدة
    int remainingImagesCount =
        widget.initialImagePaths.length - deletedImagePaths.length;
    int totalImages = remainingImagesCount + storyFiles.length;

    // التحقق من أن هناك على الأقل صورة واحدة
    if (totalImages <= 0) {
      Constants.showToast(msg: "يجب أن تحتوي الستوري على صورة واحدة على الأقل");
      return; // عدم إرسال الطلب
    }

    // تنفيذ التعديل
    cubit.editStory(
      storyId: widget.storyId,
      title: titleController.text,
      gate: selectedGate,
      condition: selectedCondition,
      newFiles: storyFiles,
      deletedPaths: deletedImagePaths,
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

  void clearFields() {
    titleController.clear();
    storyFiles.clear();
    deletedImagePaths.clear();
    selectedGate = null;
    selectedCondition = null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StoriesCubit, StoriesState>(
      listener: (context, state) {
        if (state is EditStoryLoading) {
          _showLoadingDialog(context);
        } else if (state is EditStorySuccess) {
          Navigator.of(context).pop(); // إغلاق اللودنج
          Constants.showToast(msg: "تم التعديل بنجاح");
          // إعادة تعيين الحقول
          clearFields(); // ← هنا نضيف تفريغ الحقول

          // storyFiles.clear();
          Navigator.pop(context); // إغلاق الديالوج
          context.pushNamed(Routes.profileScreen);
        } else if (state is EditStoryError) {
          Navigator.of(context).pop(); // إغلاق اللودنج
          Constants.showToast(msg: "حدث خطأ أثناء التعديل");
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Title Description - Centered
                Center(
                  child: Column(
                    children: [
                      Text(
                        "Edit Storydd",
                        style: TextStyles.font20BlackBold(context),
                        textAlign: TextAlign.center,
                      ),
                      verticalSpace(8.h),
                      Text(
                        "Edit your story details and add new photos if needed.",
                        style: TextStyles.font14GrayRegular(context),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                verticalSpace(24.h),

                /// Horizontal Scrollable Images Viewer
                SizedBox(
                  height: 100.h,
                  child: Row(
                    children: [
                      // زر الإضافة الثابت على اليسار
                      GestureDetector(
                        onTap: getGalleryImages,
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
                          child: isLoadingImages
                              ? Center(
                                  child: CircularProgressIndicator(
                                    color: ColorsManager.deepGold(context),
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, size: 32.r),
                                    Text("Add More",
                                        textAlign: TextAlign.center),
                                  ],
                                ),
                        ),
                      ),

                      // قائمة الصور المختارة على اليمين
                      Expanded(
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.initialImagePaths.length +
                              storyFiles.length,
                          itemBuilder: (context, index) {
                            if (index < widget.initialImagePaths.length) {
                              String imagePath =
                                  widget.initialImagePaths[index];

                              if (deletedImagePaths.contains(imagePath)) {
                                return Container(); // ← لا تعرض الصور المحذوفة
                              }

                              return Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Container(
                                    width: 100.w,
                                    margin: EdgeInsets.all(8.r),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      image: DecorationImage(
                                        image: NetworkImage(
                                            "${ApiConstants.imageApi}$imagePath"),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        _showDeleteDialog(context, imagePath),
                                    icon: Icon(Icons.delete,
                                        color: Colors.red, size: 20.r),
                                  ),
                                ],
                              );
                            } else {
                              final fileIndex =
                                  index - widget.initialImagePaths.length;

                              return Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Container(
                                    width: 100.w,
                                    margin: EdgeInsets.all(8.r),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      image: DecorationImage(
                                        image: FileImage(
                                            File(storyFiles[fileIndex].path)),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => removeImage(fileIndex),
                                    icon: Icon(Icons.cancel,
                                        color: Colors.red, size: 20.r),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                verticalSpace(24.h),

                /// Title Label
                Text(
                  "Title",
                  style: TextStyles.font15DarkBlueMedium(context),
                  textAlign: TextAlign.left,
                ),
                verticalSpace(10.h),

                /// Title Field
                AppTextFormField(
                  hintText: 'Enter title',
                  keyboardType: TextInputType.text,
                  controller: titleController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),

                verticalSpace(24.h),

                // /// Gate Field - Read Only
                // Text(
                //   "Gate",
                //   style: TextStyles.font15DarkBlueMedium,
                // ),
                // verticalSpace(10.h),
                // AppTextFormField(
                //   hintText: 'Gate',
                //   keyboardType: TextInputType.text,
                //   controller: TextEditingController(text: selectedGate ?? 'N/A'),
                //   readOnly: true,
                //   validator: (_) => null,
                // ),
                //
                // verticalSpace(24.h),
                //
                // /// Condition Field - Read Only
                // Text(
                //   "Condition",
                //   style: TextStyles.font15DarkBlueMedium,
                // ),
                // verticalSpace(10.h),
                // AppTextFormField(
                //   hintText: 'Condition',
                //   keyboardType: TextInputType.text,
                //   controller: TextEditingController(text: selectedCondition ?? 'N/A'),
                //   readOnly: true,
                //   validator: (_) => null,
                // ),
                //
                // verticalSpace(30.h),

                /// Confirm Button (Centered)
                Row(
                  children: [
                    Expanded(
                      child: AppTextButton(
                        backgroundColor: ColorsManager.deepGold(context),
                        buttonText: 'Update',
                        textStyle: TextStyles.font11WhiteBold(context),
                        onPressed: () => _submitEdit(context),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    AskDamarotaButton(
                      phoneNumber: '971525081585',
                      title: 'damarota',
                    ),
                  ],
                ),

                verticalSpace(30.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
