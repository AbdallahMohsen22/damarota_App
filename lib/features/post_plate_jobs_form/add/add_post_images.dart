import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../cubit/add_post_cubit.dart';

/// Image picker widget dedicated to the Add Post screen.
class AddPostImages extends StatefulWidget {
  const AddPostImages({super.key});

  @override
  State<AddPostImages> createState() => _AddPostImagesState();
}

class _AddPostImagesState extends State<AddPostImages> {
  final ImagePicker picker = ImagePicker();
  static const int _maxImages = 25;

  /// Total number of filled slots (non-null) across all 25 slots.
  int _filledCount(AddPostFormCubit cubit) =>
      cubit.imageFiles.where((f) => f != null).length;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddPostFormCubit>();

    // ── Slot 0 is ALWAYS the main image slot ──
    final File? mainImage = cubit.imageFiles[0];

    // ── Additional slots: index 1..24, only filled ones are shown ──
    final List<MapEntry<int, File>> filledAdditional = [];
    for (int i = 1; i < cubit.imageFiles.length; i++) {
      if (cubit.imageFiles[i] != null) {
        filledAdditional.add(MapEntry(i, cubit.imageFiles[i]!));
      }
    }

    final int total = _filledCount(cubit);

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ══════════════════════════════════════════
          // Main Image Row (Slot 0)
          // ══════════════════════════════════════════
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 16.w,
                      color: ColorsManager.deepGold(context),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        S.of(context).adMainImageTitle,
                        style: TextStyles.font14BlackBold(context),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  S.of(context).adMainImageHint,
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: Colors.grey.shade500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          verticalSpace(8),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: mainImage != null
                // Slot 0 has an image → show it with a delete button
                ? _buildImageTile(context, mainImage, slotIndex: 0)
                // Slot 0 is empty → show the "add main image" button
                : _buildMainAddButton(context, cubit),
          ),
          verticalSpace(14),

          // ══════════════════════════════════════════
          // Additional Images Row (Slots 1..24)
          // ══════════════════════════════════════════
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${S.of(context).additionalImagesTitle} ($total/$_maxImages)',
                  style: TextStyles.font14BlackBold(context),
                ),
                SizedBox(height: 2.h),
                Text(
                  S.of(context).minImagesNote,
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: Colors.grey.shade500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          verticalSpace(8),

          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // "Add more" button — only visible once main slot is filled
                // and there is still room
                if (mainImage != null && total < _maxImages) ...[
                  _buildAdditionalAddButton(context, cubit),
                  if (filledAdditional.isNotEmpty) horizontalSpace(8),
                ],

                // Filled additional slots (in their original positions)
                ...filledAdditional.asMap().entries.map((listEntry) {
                  final trueSlotIndex = listEntry.value.key;
                  final file = listEntry.value.value;
                  final isLast = listEntry.key == filledAdditional.length - 1;
                  return Row(
                    children: [
                      _buildImageTile(context, file, slotIndex: trueSlotIndex),
                      if (!isLast) horizontalSpace(5),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // "Add main image" button (slot 0 empty)
  // Picks a SINGLE image and places it specifically in slot 0.
  // ─────────────────────────────────────────────────────────
  Widget _buildMainAddButton(BuildContext context, AddPostFormCubit cubit) {
    return GestureDetector(
      onTap: () => _showMainImageSourceSheet(cubit),
      child: Container(
        width: 80.w,
        height: 60.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            width: 1.5,
            color: ColorsManager.deepGold(context),
          ),
          color: ColorsManager.moreLightGray(context),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate,
              size: 24.w,
              color: ColorsManager.deepGold(context),
            ),
            SizedBox(height: 2.h),
            Text(
              S.of(context).addImage,
              style: TextStyle(
                fontSize: 9.sp,
                foreground: ColorsManager.deepGoldPaint(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // "Add more images" button (additional row)
  // Picks one or more images and places them in slots 1..24.
  // ─────────────────────────────────────────────────────────
  Widget _buildAdditionalAddButton(
    BuildContext context,
    AddPostFormCubit cubit,
  ) {
    return GestureDetector(
      onTap: () => _showAdditionalImageSourceSheet(cubit),
      child: Container(
        width: 80.w,
        height: 60.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            width: 1.5,
            color: ColorsManager.deepGold(context),
          ),
          color: ColorsManager.moreLightGray(context),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate,
              size: 24.w,
              color: ColorsManager.deepGold(context),
            ),
            SizedBox(height: 2.h),
            Text(
              S.of(context).addImages,
              style: TextStyle(
                fontSize: 9.sp,
                foreground: ColorsManager.deepGoldPaint(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // Image tile with number badge + delete button
  // slotIndex is the TRUE index in cubit.imageFiles
  // ─────────────────────────────────────────────────────────
  Widget _buildImageTile(
    BuildContext context,
    File file, {
    required int slotIndex,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 80.w,
          height: 60.h,
          decoration: BoxDecoration(
            image: DecorationImage(image: FileImage(file), fit: BoxFit.cover),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(width: 1.5, color: Colors.grey),
          ),
        ),
        // Delete button
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => _removeImageAtSlot(slotIndex),
            child: CircleAvatar(
              radius: 11.w,
              backgroundColor: Colors.black54,
              child: FaIcon(
                FontAwesomeIcons.xmark,
                color: Colors.white,
                size: 11.w,
              ),
            ),
          ),
        ),
        // Slot number badge (1-based display)
        Positioned(
          bottom: 2,
          left: 4,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${slotIndex + 1}',
              style: TextStyle(color: Colors.white, fontSize: 9.sp),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────
  // Remove image at a specific slot index.
  // Slot 0 removal → shows "add main image" button again.
  // Slot 1+ removal → that slot becomes null; others stay put.
  // ─────────────────────────────────────────────────────────
  void _removeImageAtSlot(int slotIndex) {
    final cubit = context.read<AddPostFormCubit>();
    setState(() {
      cubit.imageFiles[slotIndex] = null;
    });
  }

  // ─────────────────────────────────────────────────────────
  // Bottom sheet for MAIN image (slot 0) — single pick only
  // ─────────────────────────────────────────────────────────
  void _showMainImageSourceSheet(AddPostFormCubit cubit) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(S.of(ctx).chooseFromGallery),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _pickMainImageFromGallery(cubit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(S.of(ctx).takeFromCamera),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _pickMainImageFromCamera(cubit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: Text(S.of(ctx).cancel),
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────
  // Bottom sheet for ADDITIONAL images (slots 1..24)
  // ─────────────────────────────────────────────────────────
  void _showAdditionalImageSourceSheet(AddPostFormCubit cubit) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(S.of(ctx).chooseFromGallery),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _pickAdditionalFromGallery(cubit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(S.of(ctx).takeFromCamera),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _pickAdditionalFromCamera(cubit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: Text(S.of(ctx).cancel),
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────
  // Pick a SINGLE image for slot 0 from gallery
  // ─────────────────────────────────────────────────────────
  Future<void> _pickMainImageFromGallery(AddPostFormCubit cubit) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;
    setState(() {
      cubit.imageFiles[0] = File(pickedFile.path);
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick a SINGLE image for slot 0 from camera
  // ─────────────────────────────────────────────────────────
  Future<void> _pickMainImageFromCamera(AddPostFormCubit cubit) async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    setState(() {
      cubit.imageFiles[0] = File(pickedFile.path);
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick one or more images for slots 1..24 from gallery.
  // Always searches for an empty slot starting from index 1.
  // ─────────────────────────────────────────────────────────
  Future<void> _pickAdditionalFromGallery(AddPostFormCubit cubit) async {
    final remaining = _maxImages - _filledCount(cubit);
    if (remaining <= 0) return;

    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;

    setState(() {
      int added = 0;
      for (final xFile in pickedFiles) {
        if (added >= remaining) break;
        // Find next empty slot starting from index 1 (never touch slot 0)
        final emptySlot = cubit.imageFiles.indexWhere((f) => f == null, 1);
        if (emptySlot == -1) break;
        cubit.imageFiles[emptySlot] = File(xFile.path);
        added++;
      }
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick a SINGLE image for slots 1..24 from camera.
  // ─────────────────────────────────────────────────────────
  Future<void> _pickAdditionalFromCamera(AddPostFormCubit cubit) async {
    if (_filledCount(cubit) >= _maxImages) return;

    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    setState(() {
      // Find next empty slot starting from index 1 (never touch slot 0)
      final emptySlot = cubit.imageFiles.indexWhere((f) => f == null, 1);
      if (emptySlot != -1) {
        cubit.imageFiles[emptySlot] = File(pickedFile.path);
      }
    });
  }
}
