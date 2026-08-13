import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/auth/login/model/UserModel.dart';
import 'package:damarota_new/updat_controller/app_version_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:video_player/video_player.dart';
import 'package:dio/dio.dart';

import '../../features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../features/main_category/cuibt/main_category_cuibt.dart';
import '../../features/main_category/cuibt/main_category_state.dart';
import '../shared_constants.dart';

class SplashVideoScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashVideoScreen({Key? key, required this.nextScreen})
    : super(key: key);

  @override
  State<SplashVideoScreen> createState() => _SplashVideoScreenState();
}

class _SplashVideoScreenState extends State<SplashVideoScreen> {
  late VideoPlayerController _controller;
  bool _hasNavigated = false; // لمنع التنقل أكثر من مرة
  VoidCallback? _listener;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoryCubit>().fetchCategories();
        _prewarmCategoryImages();

        // ✅ Start profile fetch during splash so it's ready when DamarotaScreen loads
        if (uId != null) {
          context.read<GetProfileCubit>().getProfile(uId!);
        }
      }
    });
    _controller = VideoPlayerController.asset("assets/images/splash.mp4");
    AppVersionService.checkAppVersion(context);
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;

          setState(() {}); // تحديث الواجهة بعد التهيئة

          _controller.setLooping(false);
          _controller.setVolume(1.0);

          // إضافة الـ listener بعد التهيئة
          _listener = () {
            if (!mounted || _hasNavigated) return;

            // التحقق من انتهاء الفيديو بشكل أفضل
            if (_controller.value.isInitialized &&
                _controller.value.duration.inMilliseconds > 0) {
              final position = _controller.value.position;
              final duration = _controller.value.duration;

              // التحقق من انتهاء الفيديو - عندما يصل الفيديو للنهاية ويتوقف
              if (position >= duration && !_controller.value.isPlaying) {
                _hasNavigated = true;
                _controller.pause();
                // استخدام Future.microtask للتأكد من التنقل بعد اكتمال الإطار الحالي
                Future.microtask(() async {
                  // حاول زيادة عداد الزائرين، لكن لا تمنع التنقل إن فشل الطلب
                  await _countVisitor();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => widget.nextScreen),
                    );
                  }
                });
              }
              // التحقق أيضاً عندما يكون الفيديو قريباً جداً من النهاية (هامش 50ms)
              else if (duration.inMilliseconds > 0 &&
                  position.inMilliseconds >= duration.inMilliseconds - 50 &&
                  !_controller.value.isPlaying) {
                _hasNavigated = true;
                _controller.pause();
                Future.microtask(() async {
                  await _countVisitor();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => widget.nextScreen),
                    );
                  }
                });
              }
            }
          };

          _controller.addListener(_listener!);

          // التأكد من بدء التشغيل بشكل صحيح
          _controller.play().then((_) {
            // التأكد من أن الفيديو يعمل
            if (mounted && !_controller.value.isPlaying) {
              // إعادة المحاولة إذا لم يبدأ التشغيل
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted && !_controller.value.isPlaying) {
                  _controller.play();
                }
              });
            }
          });
        })
        .catchError((error) {
          // في حالة حدوث خطأ، الانتقال مباشرة للشاشة التالية
          if (mounted && !_hasNavigated) {
            _hasNavigated = true;
            // تأكد من محاولة زيادة العداد لكن لا تمنع التنقل إذا فشل
            Future.microtask(() async {
              await _countVisitor();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => widget.nextScreen),
                );
              }
            });
          }
        });
  }

  void _prewarmCategoryImages() {
    final state = context.read<CategoryCubit>().state;
    if (state is CategoryLoaded) {
      // Cache was available instantly — pre-warm now
      for (final cat in state.categories) {
        precacheImage(
          CachedNetworkImageProvider("${ApiConstants.imageApi}${cat.image}"),
          context,
        );
      }
    } else {
      // Wait for API to finish, then pre-warm
      context
          .read<CategoryCubit>()
          .stream
          .firstWhere((s) => s is CategoryLoaded)
          .then((s) {
            if (mounted) {
              for (final cat in (s as CategoryLoaded).categories) {
                precacheImage(
                  CachedNetworkImageProvider(
                    "${ApiConstants.imageApi}${cat.image}",
                  ),
                  context,
                );
              }
            }
          });
    }
  }

  // يحاول ارسال طلب POST للمسار الذي زودتنا به لزيادة عداد الزائرين.
  // هذا مكمل غير حرج: أي خطأ أو انتهاء المهلة سيتم تجاهله.
  Future<void> _countVisitor() async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 5),
          headers: {'accept': 'text/plain'},
        ),
      );

      // لا نرسل جسم (كما في الـ curl المقدم). إذا احتجت إضافة بيانات، حدث هنا.
      final response = await dio.post(
        ApiConstants.isLocal
            ? 'http://192.168.70.169:5081/api/Visitor'
            : "https://damarotaportal-001-site1.gtempurl.com/api/Visitor",
      );
      print("visitor ${response.data}");
    } catch (e) {
      print("visitor error: $e");
      // تجاهل الأخطاء عمداً — لا نريد منع التنقل للمستخدم
    }
  }

  @override
  void dispose() {
    if (_listener != null) {
      _controller.removeListener(_listener!);
    }
    _controller.pause();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _controller.value.isInitialized
          ? Center(
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                height:
                    MediaQuery.of(context).size.width /
                    _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            )
          : Container(),
    );
  }
}
