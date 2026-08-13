import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../core/shared_constants.dart';
import '../../features/get_all_subscribers/cuibt/all_subscriber_cuibt.dart';

class SplashVideoScreen extends StatefulWidget {
  // 🔽 FIX: main.dart calls `SplashVideoScreen(nextScreen: initialScreen)`,
  // but this widget didn't declare a `nextScreen` field at all (it just
  // hardcoded navigation to HomeScreen once the video ended). Added the
  // field and used it below instead of the hardcoded HomeScreen.
  final Widget nextScreen;

  const SplashVideoScreen({Key? key, required this.nextScreen})
    : super(key: key);

  @override
  State<SplashVideoScreen> createState() => _SplashVideoScreenState();
}

class _SplashVideoScreenState extends State<SplashVideoScreen> {
  late VideoPlayerController _controller;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // 🔽 FIX (Community Screen shows blank on first open / data takes long
    // to appear): kick off the followers/subscribers fetch here, while the
    // splash video is playing, instead of only starting it the moment the
    // person opens the Community screen. By the time the video ends and we
    // navigate away, SubscriberFollowerCubit already has the data cached in
    // memory (and on disk via AppCacheService), so CommunityScreen's
    // getAllFollowers/getAllSubscribers calls hit the in-memory/disk cache
    // instantly instead of waiting on a fresh network round trip.
    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;
    if (effectiveUserId != null && effectiveUserId.isNotEmpty) {
      final subscriberCubit = context.read<SubscriberFollowerCubit>();
      subscriberCubit.getAllFollowers(effectiveUserId);
      subscriberCubit.getAllSubscribers(effectiveUserId);
    }

    _controller = VideoPlayerController.asset('assets/images/splashvideo.mp4')
      ..initialize().then((_) {
        setState(() {}); // لتحديث الواجهة بعد تحميل الفيديو
        _controller.play();
      });

    // إعادة التوجيه عند انتهاء الفيديو
    _controller.addListener(() {
      if (!_hasNavigated &&
          _controller.value.position >= _controller.value.duration) {
        _hasNavigated = true;
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => widget.nextScreen));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // خلفية سوداء لتتماشى مع الفيديو
      body: _controller.value.isInitialized
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.contain, // يملأ الشاشة ويقص حسب الحاجة
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
