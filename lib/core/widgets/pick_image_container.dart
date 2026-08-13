import 'dart:io';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// class PickImageContainer extends StatefulWidget {
//   final File? imageFile;
//   final Function()? getGalleryImage;
//   final Function()? removeImage;
//   PickImageContainer(
//       {super.key,
//       required this.imageFile,
//       required this.getGalleryImage,
//       required this.removeImage});

//   @override
//   State<PickImageContainer> createState() => _PickImageContainerState();
// }

// class _PickImageContainerState extends State<PickImageContainer> {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         widget.imageFile != null
//             ? Stack(
//                 alignment: AlignmentDirectional.bottomEnd,
//                 children: [
//                   Container(
//                       width: 80.w,
//                       height: 60.h,
//                       decoration: BoxDecoration(
//                         image: DecorationImage(
//                             image: FileImage(widget.imageFile!),
//                             fit: BoxFit.fill),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(width: 1.5, color: Colors.grey),
//                         color: Colors.transparent,
//                       )),
//                   IconButton(
//                       onPressed: () {
//                         setState(() {
//                           widget.removeImage!();
//                         });
//                       },
//                       icon: CircleAvatar(
//                         radius: 15.0.w,
//                         backgroundColor: Colors.white.withOpacity(0.4),
//                         child: const Icon(
//                           FontAwesomeIcons.xmark,
//                           color: Colors.black,
//                           size: 15.0,
//                         ),
//                       )),
//                 ],
//               )
//             : Stack(
//                 alignment: AlignmentDirectional.center,
//                 children: [
//                   Container(
//                       width: 80.w,
//                       height: 60.h,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(width: 1.5, color: Colors.grey),
//                         color: Colors.transparent,
//                       )),
//                   // CircleAvatar(
//                   //   radius: 35.0.w,
//                   //   backgroundImage: const NetworkImage(
//                   //       'https://www.uochb.cz/user-photo/default.jpg'),
//                   //   backgroundColor: Colors.transparent,
//                   // ),
//                   IconButton(
//                       onPressed: () {
//                         setState(() {
//                           widget.getGalleryImage!();
//                         });
//                       },
//                       icon: CircleAvatar(
//                         radius: 15.0.w,
//                         backgroundColor: Colors.black,
//                         child: Icon(
//                           Icons.photo,
//                           color: Colors.white,
//                           size: 13.0.w,
//                         ),
//                       )),
//                 ],
//               ),
//       ],
//     );
//   }
// }

import 'package:video_player/video_player.dart';

class PickImageContainer extends StatefulWidget {
  final File? imageFile;
  final File? videoFile;
  final Function()? getGalleryImage;
  final Function()? getGalleryVideo;
  final Function()? removeImage;
  final Function()? removeVideo;
  final bool isVideo;
  final String? videoUrl;

  const PickImageContainer({
    super.key,
    required this.imageFile,
    this.videoFile,
    required this.getGalleryImage,
    this.getGalleryVideo,
    required this.removeImage,
    this.removeVideo,
    this.isVideo = false,
    this.videoUrl,
  });

  @override
  State<PickImageContainer> createState() => _PickImageContainerState();
}

class _PickImageContainerState extends State<PickImageContainer> {
  VideoPlayerController? _videoController;

  // @override
  // void initState() {
  //   super.initState();
  //   if (widget.videoFile != null) {
  //     _initializeVideoPlayer(widget.videoFile!);
  //   }
  // }
  @override
  void didUpdateWidget(covariant PickImageContainer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.videoFile != null && widget.videoFile != oldWidget.videoFile) {
      _videoController?.dispose();
      _initializeVideoPlayerFile(widget.videoFile!);
    } else if (widget.videoFile == null &&
        widget.videoUrl != null &&
        widget.videoUrl != oldWidget.videoUrl) {
      _videoController?.dispose();
      _initializeVideoPlayerNetwork(widget.videoUrl!);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.videoFile != null) {
      _initializeVideoPlayerFile(widget.videoFile!);
    } else if (widget.videoUrl != null) {
      _initializeVideoPlayerNetwork(widget.videoUrl!);
    }
  }

  void _initializeVideoPlayerFile(File file) {
    _videoController = VideoPlayerController.file(file)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
      });
  }

  void _initializeVideoPlayerNetwork(String url) {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
      });
  }

  void _initializeVideoPlayer(File videoFile) {
    _videoController = VideoPlayerController.file(videoFile)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
      });
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        widget.imageFile != null
            ? Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  Container(
                    width: 80.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: FileImage(widget.imageFile!),
                        fit: BoxFit.fill,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(width: 1.5, color: Colors.grey),
                      color: Colors.transparent,
                    ),
                  ),
                  IconButton(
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
                ],
              )
            : widget.videoFile != null || widget.videoUrl != null
            ? Stack(
                alignment: AlignmentDirectional.bottomEnd,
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
                      color: Colors.transparent,
                    ),
                    child:
                        _videoController != null &&
                            _videoController!.value.isInitialized
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: AspectRatio(
                              aspectRatio: _videoController!.value.aspectRatio,
                              child: VideoPlayer(_videoController!),
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.videocam,
                              size: 30.w,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        widget.removeVideo!();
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
                ],
              )
            : Stack(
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
                      color: Colors.transparent,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      widget.isVideo
                          ? Container()
                          : IconButton(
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
                      widget.isVideo
                          ? IconButton(
                              onPressed: () {
                                setState(() {
                                  widget.getGalleryVideo!();
                                });
                              },
                              icon: CircleAvatar(
                                radius: 15.0.w,
                                backgroundColor: Colors.black,
                                child: Icon(
                                  Icons.videocam,
                                  color: Colors.white,
                                  size: 13.0.w,
                                ),
                              ),
                            )
                          : Container(),
                    ],
                  ),
                ],
              ),
      ],
    );
  }
}
