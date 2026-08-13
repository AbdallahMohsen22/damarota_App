import 'dart:io';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class PickImage extends StatefulWidget {
  final String? title;
  final File? imageFile;
  final Function()? getGalleryImage;
  final Function()? removeImage;
  final VoidCallback? onTitleTap;
  final bool isDataSaved; // Indicator for saved data
  const PickImage({
    super.key,
    required this.title,
    required this.imageFile,
    required this.getGalleryImage,
    required this.removeImage,
    this.onTitleTap,
    this.isDataSaved = false,
  });

  @override
  State<PickImage> createState() => _PickImageState();
}

class _PickImageState extends State<PickImage> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        widget.imageFile != null
            ? Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  // Rectangle image container
                  Container(
                    width: 70.0.w,
                    height: 70.0.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        8.0.r,
                      ), // Optional rounded corners
                      image: DecorationImage(
                        image: FileImage(widget.imageFile!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -5.w,
                    bottom: -5.w,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          widget.removeImage!();
                        });
                      },
                      icon: CircleAvatar(
                        radius: 15.0.w,
                        backgroundColor: Colors.white.withOpacity(0.4),
                        child: const FaIcon(
                          FontAwesomeIcons.xmark,
                          color: Colors.black,
                          size: 15.0,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  // Rectangle placeholder container
                  Container(
                    width: 70.0.w,
                    height: 70.0.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        8.0.r,
                      ), // Optional rounded corners
                      image: const DecorationImage(
                        image: AssetImage('assets/images/default.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -5.w,
                    bottom: -5.w,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          widget.getGalleryImage!();
                        });
                      },
                      icon: CircleAvatar(
                        radius: 15.0.w,
                        backgroundColor: Colors.black,
                        child: Icon(
                          Icons.photo,
                          color: Colors.white,
                          size: 13.0.w,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
        verticalSpace(5),
        Column(
          children: [
            GestureDetector(
              onTap: widget.onTitleTap,
              child: Text(
                widget.title!,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                  color: widget.onTitleTap != null
                      ? Theme.of(context).textTheme.bodyLarge!.color
                      : Theme.of(context).textTheme.bodyLarge!.color,
                  decoration: widget.onTitleTap != null
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (widget.isDataSaved)
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 12.sp, color: Colors.green),
                    SizedBox(width: 4.w),
                    Text(
                      'Saved',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
