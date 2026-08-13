import 'dart:io';

import 'package:damarota_new/core/helpers/extensitions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/helpers/spacing.dart';
import '../../core/networking/api_constants.dart';
import '../../core/shared_constants.dart';
import '../../core/theming/colors.dart';
import '../../core/theming/styles.dart';
import '../../core/widgets/app_text_booton.dart';
import '../../core/widgets/app_text_form_field.dart';
import '../../core/widgets/ask_damarota_button.dart';
import '../../core/widgets/pick_image_container.dart';
import '../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../home/screens/damarota_page_screens/profile_subscriber_screen/profile.dart';
import 'cuibt/reels_cuibt.dart';
import 'cuibt/reels_state.dart';

class EditReelDialogContent extends StatefulWidget {
  final int reelId;
  final String initialTitle;
  final String initialVideoPath;

  const EditReelDialogContent({
    Key? key,
    required this.reelId,
    required this.initialTitle,
    required this.initialVideoPath,
  }) : super(key: key);

  @override
  State<EditReelDialogContent> createState() => _EditReelDialogContentState();
}

class _EditReelDialogContentState extends State<EditReelDialogContent> {
  late TextEditingController titleController;
  File? newVideoFile;
  final ImagePicker picker = ImagePicker();
  late String initialVideoUrl;
  bool isVideoAvailable = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle);
    initialVideoUrl = widget.initialVideoPath.startsWith("http")
        ? widget.initialVideoPath
        : "${ApiConstants.imageApi}${widget.initialVideoPath}";

    isVideoAvailable = initialVideoUrl.isNotEmpty;
  }
  @override
  void dispose() {
    // عند إغلاق الديالوج (سواء تعديل أو بدون تعديل) تفريغ الحقول
    clearFields();
    super.dispose();
  }

  void clearFields() {
    titleController.clear();
    newVideoFile = null;
    initialVideoUrl = ''; // لو تريد إعادة تعيين الرابط الأصلي أيضاً
  }
  Future<void> pickVideo() async {
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        newVideoFile = File(pickedFile.path);
        isVideoAvailable = true;
      });
    }
  }

  void removeVideo() {
    print("Delete Video");
    setState(() {
      newVideoFile = null;
      initialVideoUrl = '';
      isVideoAvailable = false;
    });
    print("newVideoFile: $newVideoFile");
    print("initialVideoUrl: $initialVideoUrl");
  }
  void _submitEdit(BuildContext context) {
    final cubit = ReelsCubit.get(context)!;
    if (!isVideoAvailable) {
      Constants.showToast(msg: "لا يمكن التعديل دون إرفاق فيديو");
      return;
    }
    // منع التعديل دون وجود فيديو (جديد أو قديم)
    // if (newVideoFile == null && widget.initialVideoPath.isEmptyOrNull) {
    //   Constants.showToast(msg: "لا يمكن التعديل دون إرفاق فيديو");
    //   return;
    // }

    cubit.editReel(
      reelId: widget.reelId,
      newTitle: titleController.text,
      newVideoFile: newVideoFile,
    );
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>  Center(
        child: CircularProgressIndicator(color: ColorsManager.deepGold(context)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReelsCubit, ReelsState>(
      listener: (context, state) {
        if (state is EditReelLoading) {
          _showLoadingDialog(context);
        } else if (state is EditReelSuccess) {
          Navigator.pop(context); // إغلاق اللودنج
          Constants.showToast(msg: "تم تعديل الريلز بنجاح");
          clearFields();
          Navigator.pop(context); // إغلاق الديالوج
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: GetProfileCubit()..getProfile(uId!),
                child: const ProfileScreen(),
              ),
            ),
          );
        } else if (state is EditReelError) {
          Navigator.pop(context); // إغلاق اللودنج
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
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// عنوان التعديل
                  Text(
                    "Update Trend",
                    style: TextStyles.font20BlackBold(context),
                    textAlign: TextAlign.center,
                  ),
                  verticalSpace(8.h),

                  /// وصف العملية
                  Text(
                    "You Can Edit The Title Or Replace The Video.",
                    style: TextStyles.font12GrayRegular(context),
                    textAlign: TextAlign.center,
                  ),
                  verticalSpace(24.h),

                  /// حاوية اختيار الفيديو
                  PickImageContainer(
                    imageFile: null,
                    videoFile: newVideoFile,
                    videoUrl: newVideoFile == null && initialVideoUrl.isNotEmpty ? initialVideoUrl : null,
                    getGalleryImage: () {},
                    getGalleryVideo: pickVideo,
                    removeImage: () {},
                    removeVideo: removeVideo,
                    isVideo: true,
                  ),

                  verticalSpace(24.h),

                  /// حقل العنوان
                  Text(
                    "Title",
                    style: TextStyles.font15DarkBlueMedium(context),
                  ),
                  verticalSpace(10.h),
                  AppTextFormField(
                    hintText: 'Enter New Title',
                    keyboardType: TextInputType.text,
                    controller: titleController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),

                  verticalSpace(30.h),

                  /// زر التحديث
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
                      SizedBox(width: 8,),
                      Expanded(
                        child: AskDamarotaButton(
                          phoneNumber: '971525081585',
                          title: 'damarota',
                        ),
                      ),
                    ],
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
}

/// امتداد للتحقق من سلسلة فارغة أو null
extension StringExtension on String? {
  bool get isEmptyOrNull {
    return this == null || this!.trim().isEmpty;
  }
}