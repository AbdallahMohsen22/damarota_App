// import 'dart:io';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
//
// import '../../../../core/helpers/spacing.dart';
// import '../../../../core/theming/colors.dart';
// import '../../../../core/theming/styles.dart';
// import '../../../../core/widgets/app_text_booton.dart';
// import '../../../../core/widgets/app_text_form_field.dart';
// import '../../../../core/widgets/pick_image_container.dart';
// import '../../../../core/helpers/extensitions.dart';
// import '../../core/shared_constants.dart';
//
// // أنواع المحتوى المدعومة
// enum MediaType { story, reel }
//
// // دالة إضافة الميديا (ستُمرر حسب النوع)
// typedef AddMediaFunction = Future<void> Function(String subCategoryId);
//
// class AddMediaDialog extends StatefulWidget {
//   final MediaType type;
//   final AddMediaFunction onAddMedia;
//
//   const AddMediaDialog({
//     super.key,
//     required this.type,
//     required this.onAddMedia,
//   });
//
//   @override
//   State<AddMediaDialog> createState() => _AddMediaDialogState();
// }
//
// class _AddMediaDialogState extends State<AddMediaDialog> {
//   final formKey = GlobalKey<FormState>();
//   final TextEditingController titleController = TextEditingController();
//
//   File? imageFile;
//   File? videoFile;
//
//   // يمكنك استخدام ImagePicker هنا أو تمريره من خارج الديالوج
//   final ImagePicker picker = ImagePicker();
//
//   late String hintText;
//   late String dialogTitle;
//   late String confirmButtonText;
//
//   @override
//   void initState() {
//     super.initState();
//     _initMediaType();
//   }
//
//   void _initMediaType() {
//     switch (widget.type) {
//       case MediaType.story:
//         hintText = 'Select Image for Story';
//         dialogTitle = 'ADD STORY';
//         confirmButtonText = 'Add Story';
//         break;
//       case MediaType.reel:
//         hintText = 'Select Video or Image for Reel';
//         dialogTitle = 'ADD REELS';
//         confirmButtonText = 'Add Reel';
//         break;
//     }
//   }
//
//   Future<void> _pickMedia() async {
//     if (widget.type == MediaType.story) {
//       final XFile? file = await picker.pickImage(source: ImageSource.gallery);
//       if (file != null) {
//         setState(() {
//           imageFile = File(file.path);
//           videoFile = null; // Reset video if exists
//         });
//       }
//     } else if (widget.type == MediaType.reel) {
//       final pickedVideo = await picker.pickVideo(source: ImageSource.gallery);
//       if (pickedVideo != null) {
//         setState(() {
//           videoFile = File(pickedVideo.path);
//           imageFile = null; // Reset image if exists
//         });
//       }
//     }
//   }
//
//   void _removeMedia() {
//     setState(() {
//       imageFile = null;
//       videoFile = null;
//     });
//   }
//
//   void _showLoadingDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(
//         child: CupertinoActivityIndicator(
//           color: ColorsManager.mainBlue,
//           radius: 20,
//         ),
//       ),
//     );
//   }
//
//   Future<void> _submit(BuildContext context) async {
//     if (formKey.currentState!.validate()) {
//       if ((imageFile != null || videoFile != null) &&
//           titleController.text.isNotEmpty) {
//         _showLoadingDialog(context);
//
//         // محاكاة جلب subCategoryID - استبدل هذا بالقيمة الحقيقية لاحقًا
//         final String? subCategoryId = await _getSubCategoryId();
//
//         if (subCategoryId != null) {
//           try {
//             await widget.onAddMedia(subCategoryId);
//             Navigator.of(context).pop(); // إغلاق الـ Loading Dialog
//             Constants.showToast(msg: "تمت الإضافة بنجاح");
//             Navigator.of(context).pop(); // إغلاق الديالوج بعد الإضافة
//           } catch (e) {
//             Navigator.of(context).pop(); // إغلاق الـ Loading Dialog
//             Constants.showToast(msg: "حدث خطأ أثناء الإضافة");
//           }
//         } else {
//           Navigator.of(context).pop(); // إغلاق الـ Loading Dialog
//           Constants.showToast(msg: 'فشل في العثور على الفئة الفرعية');
//         }
//       } else {
//         Constants.showToast(msg: "يرجى اختيار ملف وكتابة عنوان");
//       }
//     }
//   }
//
//   Future<String?> _getSubCategoryId(String city, String zone) async {
//     // يجب استبدال هذه الدالة بتنفيذ حقيقي من الكيوبت
//     return "dummy_sub_category_id"; // ← سيتم استبدالها لاحقًا
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               dialogTitle,
//               style: TextStyles.font14BlackBold,
//             ),
//             verticalSpace(6),
//             Text(
//               widget.type == MediaType.story
//                   ? "Add your Story"
//                   : "Add Video to your Reels",
//               style: TextStyles.font12BlackBold,
//             ),
//             verticalSpace(16.h),
//             PickImageContainer(
//               imageFile: imageFile,
//               videoFile: videoFile,
//               getGalleryImage: _pickMedia,
//               getGalleryVideo: () =>
//               widget.type == MediaType.reel ? _pickMedia() : null,
//               removeImage: _removeMedia,
//               removeVideo: _removeMedia,
//               isVideo: widget.type == MediaType.reel,
//             ),
//             verticalSpace(16.h),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.start,
//               children: [
//                 Text("Title", style: TextStyles.font14BlackBold),
//               ],
//             ),
//             verticalSpace(8.h),
//             AppTextFormField(
//               controller: titleController,
//               hintText: 'Enter Title',
//               keyboardType: TextInputType.text,
//               validator: (value) {
//                 if (value == null || value.isEmpty) {
//                   return 'Please enter a valid Title';
//                 }
//                 return null;
//               },
//             ),
//             verticalSpace(16.h),
//             AppTextButton(
//               buttonWidth: double.infinity,
//               backgroundColor: Colors.grey,
//               buttonText: confirmButtonText,
//               textStyle: TextStyles.font16BlackBold,
//               onPressed: () => _submit(context),
//             ),
//             verticalSpace(8.h),
//           ],
//         ),
//       ),
//     );
//   }
// }