import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/helpers/spacing.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/l10n.dart';
import '../cubit/edit_post_cubit.dart';

class EditPostImages extends StatefulWidget {
  const EditPostImages({super.key});

  @override
  State<EditPostImages> createState() => _EditPostImagesState();
}

class _EditPostImagesState extends State<EditPostImages> {
  final ImagePicker picker = ImagePicker();
  static const int _maxImages = 25;

  // ─────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────

  /// Returns true if slot [index] has any image (new local file OR old URL).
  bool _slotHasImage(EditPostFormCubit cubit, int index) {
    final hasNew =
        index < cubit.newImages.length && cubit.newImages[index] != null;
    final hasOld =
        index < cubit.oldImageUrls.length &&
        cubit.oldImageUrls[index].isNotEmpty;
    return hasNew || hasOld;
  }

  /// Total number of filled slots across the combined new+old lists.
  int _filledCount(EditPostFormCubit cubit) {
    final maxLen = cubit.newImages.length > cubit.oldImageUrls.length
        ? cubit.newImages.length
        : cubit.oldImageUrls.length;
    int count = 0;
    for (int i = 0; i < maxLen; i++) {
      if (_slotHasImage(cubit, i)) count++;
    }
    return count;
  }

  /// The highest occupied slot index + 1 (used to know how many slots exist).
  int _totalSlots(EditPostFormCubit cubit) {
    return cubit.newImages.length > cubit.oldImageUrls.length
        ? cubit.newImages.length
        : cubit.oldImageUrls.length;
  }

  // ─────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EditPostFormCubit>();
    final int total = _filledCount(cubit);
    final bool mainHasImage = _slotHasImage(cubit, 0);

    // Collect filled additional slots (index 1+)
    final int slots = _totalSlots(cubit);
    final List<int> filledAdditionalIndices = [
      for (int i = 1; i < slots; i++)
        if (_slotHasImage(cubit, i)) i,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ══════════════════════════════════════════
        // Main Image Row (Slot 0)
        // ══════════════════════════════════════════
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 16.w,
                color: ColorsManager.deepGold(context),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context).adMainImageTitle,
                      style: TextStyles.font14BlackBold(context),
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
            ],
          ),
        ),
        verticalSpace(8),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: mainHasImage
              // Slot 0 has content → show image tile with delete
              ? _buildSlot(context, cubit, 0)
              // Slot 0 is empty → show "add main image" button
              : _buildMainAddButton(context, cubit),
        ),
        verticalSpace(14),

        // ══════════════════════════════════════════
        // Additional Images Row (Slots 1+)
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
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // "Add more" button — only shown when main slot is filled
              // and there is still room
              if (mainHasImage && total < _maxImages) ...[
                _buildAdditionalAddButton(context, cubit),
                if (filledAdditionalIndices.isNotEmpty) horizontalSpace(8),
              ],

              // Filled additional slots (in their original positions)
              ...filledAdditionalIndices.asMap().entries.map((entry) {
                final listPosition = entry.key;
                final slotIndex = entry.value;
                final isLast =
                    listPosition == filledAdditionalIndices.length - 1;
                return Row(
                  children: [
                    _buildSlot(context, cubit, slotIndex),
                    if (!isLast) horizontalSpace(5),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────
  // "Add main image" button (slot 0 empty)
  // Picks a single image and places it in slot 0 only.
  // ─────────────────────────────────────────────────────────
  Widget _buildMainAddButton(BuildContext context, EditPostFormCubit cubit) {
    return GestureDetector(
      onTap: () => _showMainImageSourceSheet(cubit),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Container(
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
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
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
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // "Add more images" button (additional row, slots 1+)
  // ─────────────────────────────────────────────────────────
  Widget _buildAdditionalAddButton(
    BuildContext context,
    EditPostFormCubit cubit,
  ) {
    return GestureDetector(
      onTap: () => _showAdditionalImageSourceSheet(cubit),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Container(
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
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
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
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  // Image slot — shows either a new local file or an old URL.
  // Tapping opens the source sheet for that specific slot.
  // The delete button nulls out that slot without touching others.
  // ─────────────────────────────────────────────────────────
  Widget _buildSlot(BuildContext context, EditPostFormCubit cubit, int index) {
    final hasNew =
        index < cubit.newImages.length && cubit.newImages[index] != null;
    final hasOld =
        index < cubit.oldImageUrls.length &&
        cubit.oldImageUrls[index].isNotEmpty;

    Widget imageWidget;
    if (hasNew) {
      imageWidget = Image.file(
        cubit.newImages[index]!,
        width: 80.w,
        height: 60.h,
        fit: BoxFit.fill,
      );
    } else if (hasOld) {
      final url = cubit.oldImageUrls[index];
      imageWidget = CachedNetworkImage(
        imageUrl: url.startsWith('http') ? url : '${ApiConstants.imageApi}$url',
        width: 80.w,
        height: 60.h,
        fit: BoxFit.fill,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) =>
            const Center(child: Icon(Icons.broken_image, size: 40)),
      );
    } else {
      // Should not happen since we only call _buildSlot for filled slots,
      // but guard anyway.
      imageWidget = const SizedBox.shrink();
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Image container
        GestureDetector(
          onTap: () => _showSlotSourceSheet(cubit, index),
          child: Container(
            width: 80.w,
            height: 60.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(width: 1.5, color: Colors.grey),
              color: Colors.transparent,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageWidget,
            ),
          ),
        ),

        // Delete button — sets this slot to null, others untouched
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => _removeSlot(cubit, index),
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

        // Slot number badge (1-based)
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
              '${index + 1}',
              style: TextStyle(color: Colors.white, fontSize: 9.sp),
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────
  // Remove a slot:
  //   • Clears newImages[index]
  //   • If it was an old URL, removes it from oldImageUrls
  //   Other slots stay exactly where they are.
  // ─────────────────────────────────────────────────────────
  void _removeSlot(EditPostFormCubit cubit, int index) {
    setState(() {
      // Clear new image for this slot
      if (index < cubit.newImages.length) {
        cubit.newImages[index] = null;
      }
      // Clear old URL for this slot (remove at position preserves other indices)
      if (index < cubit.oldImageUrls.length) {
        cubit.oldImageUrls.removeAt(index);
      }
    });
  }

  // ─────────────────────────────────────────────────────────
  // Bottom sheet for MAIN image (slot 0) — single pick only
  // ─────────────────────────────────────────────────────────
  void _showMainImageSourceSheet(EditPostFormCubit cubit) {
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
                  await _pickMainFromGallery(cubit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(S.of(ctx).takeFromCamera),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _pickMainFromCamera(cubit);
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
  // Bottom sheet for ADDITIONAL images (slots 1+)
  // ─────────────────────────────────────────────────────────
  void _showAdditionalImageSourceSheet(EditPostFormCubit cubit) {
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
  // Bottom sheet for replacing a SPECIFIC slot (tapping an existing image)
  // ─────────────────────────────────────────────────────────
  void _showSlotSourceSheet(EditPostFormCubit cubit, int index) {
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
                  await cubit.pickImage(
                    index,
                    picker,
                    source: ImageSource.gallery,
                  );
                  setState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(S.of(ctx).takeFromCamera),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await cubit.pickImage(
                    index,
                    picker,
                    source: ImageSource.camera,
                  );
                  setState(() {});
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
  // Pick single image for slot 0 from gallery
  // ─────────────────────────────────────────────────────────
  Future<void> _pickMainFromGallery(EditPostFormCubit cubit) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;
    setState(() {
      // Clear old URL at slot 0 if it existed
      if (cubit.oldImageUrls.isNotEmpty) {
        cubit.oldImageUrls.removeAt(0);
      }
      cubit.newImages[0] = File(pickedFile.path);
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick single image for slot 0 from camera
  // ─────────────────────────────────────────────────────────
  Future<void> _pickMainFromCamera(EditPostFormCubit cubit) async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;
    setState(() {
      if (cubit.oldImageUrls.isNotEmpty) {
        cubit.oldImageUrls.removeAt(0);
      }
      cubit.newImages[0] = File(pickedFile.path);
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick one or more images for slots 1..24 from gallery.
  // Always fills the next empty slot starting from index 1.
  // ─────────────────────────────────────────────────────────
  Future<void> _pickAdditionalFromGallery(EditPostFormCubit cubit) async {
    final remaining = _maxImages - _filledCount(cubit);
    if (remaining <= 0) return;

    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;

    setState(() {
      int added = 0;
      for (final xFile in pickedFiles) {
        if (added >= remaining) break;
        // Find next empty slot starting from index 1 (never touch slot 0)
        final emptySlot = cubit.newImages.indexWhere((f) => f == null, 1);
        if (emptySlot == -1) break;
        cubit.newImages[emptySlot] = File(xFile.path);
        added++;
      }
    });
  }

  // ─────────────────────────────────────────────────────────
  // Pick single image for slots 1..24 from camera.
  // ─────────────────────────────────────────────────────────
  Future<void> _pickAdditionalFromCamera(EditPostFormCubit cubit) async {
    if (_filledCount(cubit) >= _maxImages) return;

    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    setState(() {
      // Find next empty slot starting from index 1 (never touch slot 0)
      final emptySlot = cubit.newImages.indexWhere((f) => f == null, 1);
      if (emptySlot != -1) {
        cubit.newImages[emptySlot] = File(pickedFile.path);
      }
    });
  }
}
