import 'dart:developer';
import 'package:damarota_new/features/post/widgets/alerts/parent_alert.dart';
import 'package:intl/intl.dart' as intl;
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';
import 'package:damarota_new/core/deep_link_handler.dart';
import 'package:damarota_new/core/services/DynamicLinkService.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/features/post/widgets/phone.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/helpers/DeepLinkConstants.dart';
import '../../../core/helpers/post_image_saver.dart';
import '../../../core/services/guest_auth_service.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/PostBeepBottomSheet.dart';
import '../../../generated/assets.dart';
import '../../../generated/l10n.dart';
import '../../chat/models/chat_models.dart';
import '../../chat/screens/chat_conversation_screen.dart';
import '../../home/show_need_login_sheet.dart';
import '../../like_on_post/cuibt/like_post_cuibt.dart';
import '../../share/share_dialog.dart';
import '../model/post_model.dart';

class SoundHelper {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static Future<void> playClickSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/click.mp3'), volume: 0.7);
    } catch (e) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }
}

class AnimatedButton extends StatefulWidget {
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool isPortrait;
  final bool iscall;
  final String assetPath;
  bool isClicked;
  final String assetPathClicked;
  final int postId;
  final AnimatedButtonController? controller;
  final bool showGoldShimmer;

  AnimatedButton({
    Key? key,
    required this.onTap,
    required this.width,
    required this.height,
    this.isClicked = false,
    required this.isPortrait,
    required this.assetPath,
    required this.assetPathClicked,
    this.iscall = false,
    required this.postId,
    this.controller,
    this.showGoldShimmer = false,
  }) : super(key: key);

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with TickerProviderStateMixin {
  bool _isActive = false;
  late AnimationController _popController;
  late Animation<double> _popAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseScaleAnimation;
  late Animation<double> _pulseOpacityAnimation;

  // ✅ جديد: كنترولر مستقل لدوران الشيمر الدهبي — بيترسم فوق بكسلات
  // الأيقونة نفسها (ShaderMask) مش دائرة تحتها، فمستحيل يطلع بره حدودها.
  AnimationController? _shimmerController;

  // ✅ نفس الثلاث درجات غولد المعتمدة في التطبيق
  static const _gold1 = Color(0xFFB49076);
  static const _gold2 = Color(0xFFD2B095);
  static const _gold3 = Color(0xFFEFD9B0);

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(_handleTap);
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _popAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.4,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticIn)),
        weight: 60,
      ),
    ]).animate(_popController);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _pulseScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.6,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));
    _pulseOpacityAnimation = Tween<double>(
      begin: 0.6,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));

    // ✅ لو الزرار محتاج شيمر دهبي (كول/واتساب) نبدأ الدوران فورًا.
    // المدة اتقللت لـ 1100ms بدل الـ 2000ms اللي كانت سبب بطء الحركة.
    if (widget.showGoldShimmer) {
      _shimmerController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      widget.controller?._attach(_handleTap);
    }
    // لو الخاصية اتغيرت لأي سبب (نادرًا)، نظبط الكنترولر بتاع الشيمر
    if (widget.showGoldShimmer && _shimmerController == null) {
      _shimmerController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..repeat();
    } else if (!widget.showGoldShimmer && _shimmerController != null) {
      _shimmerController?.dispose();
      _shimmerController = null;
    }
  }

  void _handleTap() async {
    if (uId != null ||
        widget.iscall ||
        (widget.assetPath == Assets.socialIcons01 ||
            widget.assetPath == Assets.socialIcons06)) {
      setState(() {
        _isActive = !_isActive;
        widget.isClicked = !widget.isClicked;
      });
      _popController.forward(from: 0).then((_) => _popController.reset());
      _pulseController.forward(from: 0).then((_) => _pulseController.reset());
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.mediumImpact();

      // ✅ NEW: Track guest interaction if guest user
      if (guestUserId != null && guestUserId!.isNotEmpty) {
        _trackGuestInteraction();
      }

      widget.onTap();
    }
  }

  Future<void> _trackGuestInteraction() async {
    try {
      final guestService = GuestAuthService();

      // Determine interaction type based on button
      String interactionType = 'share'; // default

      if (widget.assetPath == Assets.socialIcons01) {
        interactionType = 'call';
      } else if (widget.assetPath == Assets.socialIcons06) {
        interactionType = 'whatsapp';
      } else if (widget.assetPath == Assets.socialIcons03) {
        interactionType = 'share';
      }

      await guestService.trackGuestInteraction(
        postId: widget.postId,
        type: interactionType,
      );

      print('✅ Guest interaction tracked: $interactionType');
    } catch (e) {
      print('❌ Failed to track guest interaction: $e');
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    _pulseController.dispose();
    _shimmerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white70
        : Colors.grey;
    final activeColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    final Widget iconImage = Image.asset(
      widget.isClicked ? widget.assetPathClicked : widget.assetPath,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      color:
          (!widget.isClicked &&
              widget.assetPath != Assets.usedSocialIcons1 &&
              widget.assetPath != Assets.usedSocialIcons6)
          ? defaultColor
          : null,
      errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
    );

    // ✅ التفاصيل الأصلية للأيقونة (الأخضر في الواتساب، الرسمة البيضا...)
    // بتفضل ظاهرة دايمًا لأن الأيقونة الأصلية بترسم كاملة في الأول.
    // الشيمر الدهبي بقى طبقة إضافية فوقها بشفافية جزئية بس (Opacity 0.5)
    // فبيبان كلمعة/إضاءة دايرة حوالين الأيقونة، من غير ما يمسح تفاصيلها.
    final Widget displayIcon =
        (widget.showGoldShimmer && _shimmerController != null)
        ? Stack(
            alignment: Alignment.center,
            children: [
              iconImage, // ← الأصل ظاهر بالكامل زي ما هو دايمًا
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _shimmerController!,
                  builder: (context, child) {
                    return Opacity(
                      opacity: 0.5,
                      child: ShaderMask(
                        shaderCallback: (bounds) => SweepGradient(
                          transform: GradientRotation(
                            _shimmerController!.value * 6.283,
                          ),
                          colors: const [_gold1, _gold2, _gold3, _gold1],
                          stops: const [0.0, 0.33, 0.66, 1.0],
                        ).createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: child,
                      ),
                    );
                  },
                  child: iconImage,
                ),
              ),
            ],
          )
        : iconImage;

    return GestureDetector(
      onTap: uId == null && !widget.iscall
          ? () => showNeedLoginSheet(context)
          : _handleTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseScaleAnimation.value,
                child: Container(
                  width: widget.width * 2,
                  height: widget.height * 2,
                  decoration: BoxDecoration(shape: BoxShape.circle),
                ),
              );
            },
          ),
          ScaleTransition(
            scale: _popAnimation,
            child: Container(
              width: widget.width,
              height: widget.height,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
              ),
              child: Center(child: displayIcon),
            ),
          ),
        ],
      ),
    );
  }
}

class PostIcons extends StatelessWidget {
  PostIcons({
    this.postModel,
    this.onUnsave,
    super.key,
    required this.postId,
    this.repaintKey,
  });
  final VoidCallback? onUnsave;
  final Post? postModel;
  final int postId;
  final GlobalKey? repaintKey;

  final LayerLink _offerLink = LayerLink();
  final LayerLink _chatLink = LayerLink();

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = mediaQuery.orientation == Orientation.portrait;
    final post = postModel!.post!;
    final effectiveUserId = (uId != null && uId!.isNotEmpty)
        ? uId!
        : guestUserId;

    return BlocBuilder<LikeCubit, Map<int, LikePostState>>(
      builder: (context, state) {
        final postState =
            state[post.id!] ??
            LikePostState(
              isLiked: postModel!.isLikes ?? false,
              likeCount: post.likeCount ?? 0,
              isSaved: postModel!.isSave ?? false,
              saveCount: post.saveCount ?? 0,
              shareCount: post.countShare ?? 0,
              callCount: post.countCall ?? 0,
              whatsAppCount: post.countWhatsApp ?? 0,
              viewCount: post.countView ?? 0,
              beepCount: post.countBeep ?? 0,
            );

        final double iconSize = isPortrait ? 20.w : 40.w;
        final double contactIconSize = isPortrait
            ? 30.w
            : 50.w; // ✅ أكبر للـ Call/WhatsApp بس

        final bool hasChat =
            postModel?.user?.id != null && postModel!.user!.id != uId;

        // ── عنصر الـ Offer/MoneyBag — اتفصل هنا عشان يتحط في نص الصف ──
        final Widget offerItem = CompositedTransformTarget(
          link: _offerLink,
          child: _buildSingleIcon(
            context,
            count: 0,
            iconSize: iconSize,
            child: MoneyBagButton(
              size: iconSize,
              onTap: () {
                SoundHelper.playClickSound();
                showCreateAlertSheet(context: context, postModel: postModel!);
              },
            ),
          ),
        );

        // ── السطر الأول: أيقونات بدون تسمية (بترتيبها) ──────────────────
        // ✅ الترتيب الجديد: Like, Share, Save, MoneyBag(في المنتصف),
        // Download, Beep, Chat — بدل ما كانت MoneyBag في الأول.
        final List<Widget> row1Items = [
          // 1. Like — زي ما هو بالظبط، من غير تعديل
          _buildSingleIcon(
            context,
            count: postState.likeCount,
            iconSize: iconSize,
            child: AnimatedButton(
              postId: postId,
              onTap: () {
                SoundHelper.playClickSound();
                context.read<LikeCubit>().toggleLike(
                  post.id!,
                  uId!,
                  post,
                  postState.isLiked,
                  postState.isSaved,
                );
              },
              width: iconSize,
              height: iconSize,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons02,
              assetPathClicked: Assets.usedSocialIcons2,
              isClicked: postState.isLiked,
            ),
          ),

          // 2. Share — زي ما هو بالظبط
          _buildSingleIcon(
            context,
            count: postState.shareCount,
            iconSize: iconSize,
            child: AnimatedButton(
              postId: postId,
              onTap: () async {
                SoundHelper.playClickSound();
                final shareText = await _buildShareText(context, postModel!);
                await Share.share(shareText);
                context.read<LikeCubit>().addShare(
                  postId: post.id!,
                  userId: uId!,
                );
              },
              width: iconSize,
              height: iconSize,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons03,
              assetPathClicked: Assets.socialIcons03,
              isClicked: false,
            ),
          ),

          // 3. Save — زي ما هو بالظبط
          _buildSingleIcon(
            context,
            count: postState.saveCount,
            iconSize: iconSize,
            child: AnimatedButton(
              postId: postId,
              onTap: () {
                SoundHelper.playClickSound();
                context.read<LikeCubit>().toggleSave(post.id!, uId!, postState);
              },
              width: iconSize,
              height: iconSize,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons04,
              assetPathClicked: Assets.usedSocialIcons4,
              isClicked: postState.isSaved,
            ),
          ),

          // 4. Offer/MoneyBag — ✅ دلوقتي في المنتصف (index 3 من أصل 7)
          offerItem,

          // 5. Download — زي ما هو بالظبط
          _buildSingleIcon(
            context,
            count: 0,
            iconSize: iconSize,
            child: AnimatedButton(
              postId: postId,
              onTap: () async {
                SoundHelper.playClickSound();
                if (repaintKey != null) {
                  await PostImageSaver.captureAndSave(
                    context,
                    repaintKey!,
                    'post_$postId',
                  );
                }
              },
              width: iconSize,
              height: iconSize,
              isPortrait: isPortrait,
              assetPath: "assets/images/download.png",
              assetPathClicked: "assets/images/download.png",
              isClicked: false,
            ),
          ),

          // 6. Beep — زي ما هو بالظبط
          _buildSingleIcon(
            context,
            count: postState.beepCount,
            iconSize: iconSize,
            child: AnimatedButton(
              postId: postId,
              onTap: () {
                SoundHelper.playClickSound();
                final likeCubit = context.read<LikeCubit>();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => PostBeepBottomSheet(
                    userId: uId!,
                    postId: post.id!,
                    likeCubit: likeCubit,
                    fallbackState: postState,
                  ),
                );
              },
              width: iconSize,
              height: iconSize,
              isPortrait: isPortrait,
              assetPath: Assets.socialIcons05,
              assetPathClicked: Assets.socialIcons05,
              isClicked: false,
            ),
          ),

          // 7. Chat
          CompositedTransformTarget(
            link: _chatLink,
            child: Transform.translate(
              // ✅ إزاحة بصرية للأيقونة + العداد مع بعض، من غير ما تاخد
              // مساحة زيادة في الـ Row (زوّد/قلّل الرقم لحد ما يظبط)
              offset: Offset(5.w, 0),
              child: _buildSingleIcon(
                context,
                count: 0,
                iconSize: iconSize,
                child: GestureDetector(
                  onTap: () {
                    if (uId == null) {
                      showNeedLoginSheet(context);
                      return;
                    }
                    SoundHelper.playClickSound();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatConversationScreen(
                          targetUser: ChatUser(
                            id: postModel!.user!.id!,
                            userName: postModel!.user!.userName ?? '',
                            email: '',
                            isOnline: false,
                            profilePicture: postModel!.user!.imageLogo,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.chat_bubble_outline_sharp,
                    size: iconSize,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey,
                  ),
                ),
              ),
            ),
          ),
        ];

        final callController = AnimatedButtonController();
        final whatsAppController = AnimatedButtonController();

        final Widget callWidget = _buildContactIconInline(
          context,
          label: S.of(context).calld,
          count: postState.callCount,
          iconSize: contactIconSize,
          controller: callController,
          child: AnimatedButton(
            controller: callController,
            showGoldShimmer: true,
            width: contactIconSize,
            height: contactIconSize,
            postId: postId,
            iscall: true,
            onTap: () async {
              SoundHelper.playClickSound();
              if (post.mobile != null && post.mobile!.isNotEmpty) {
                callNumber(post.mobile!);
                if (guestUserId != null && guestUserId!.isNotEmpty) {
                  try {
                    await GuestAuthService().trackGuestInteraction(
                      postId: postId,
                      type: 'call',
                    );
                  } catch (e) {
                    print('Failed to track guest call: $e');
                  }
                }
                context.read<LikeCubit>().addCall(
                  postId: post.id!,
                  userId: effectiveUserId ?? "",
                  fallbackState: postState,
                );
              }
            },
            isPortrait: isPortrait,
            assetPath: Assets.usedSocialIcons1,
            assetPathClicked: Assets.usedSocialIcons1,
          ),
        );

        final Widget whatsAppWidget = _buildContactIconInline(
          context,
          label: S.of(context).sendw,
          count: postState.whatsAppCount,
          iconSize: contactIconSize,
          controller: whatsAppController,
          child: AnimatedButton(
            controller: whatsAppController,
            postId: postId,
            iscall: true,
            showGoldShimmer: true,
            onTap: () async {
              SoundHelper.playClickSound();
              if (guestUserId != null && guestUserId!.isNotEmpty) {
                try {
                  await GuestAuthService().trackGuestInteraction(
                    postId: postId,
                    type: 'whatsapp',
                  );
                } catch (e) {
                  print('Failed to track guest whatsapp: $e');
                }
              }
              context.read<LikeCubit>().addWhatsApp(
                postId: post.id!,
                userId: effectiveUserId ?? "",
                fallbackState: postState,
              );
              final shareText = await _buildShareText(context, postModel!);
              if (post.whatsapp != null && post.whatsapp!.isNotEmpty) {
                sendWhatsAppMessage(post.whatsapp!, shareText);
              } else {
                Share.share(shareText);
              }
            },
            width: contactIconSize,
            height: contactIconSize,
            isPortrait: isPortrait,
            assetPath: Assets.usedSocialIcons6,
            assetPathClicked: Assets.usedSocialIcons6,
            isClicked: false,
          ),
        );

        // ✅ صف الأيقونات العلوي — بسيط، بدون أي bottom widgets جواه
        final List<Widget> row1Columns = row1Items
            .map((w) => Expanded(child: w))
            .toList();

        return Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: ColorsManager.gray(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: row1Columns,
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [callWidget, whatsAppWidget],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// ✅ عنصر Call/WhatsApp: التسمية جنب الأيقونة من ناحية، والعداد في
  /// الناحية التانية، كل ده في صف أفقي واحد (مش عمودي زي الأول).
  Widget _buildContactIconInline(
    BuildContext context, {
    required String label,
    required int count,
    required double iconSize,
    required Widget child,
    required AnimatedButtonController controller,
  }) {
    bool isCall = label == S.of(context).calld;

    final countText = Text(
      intl.NumberFormat.decimalPattern('en_US').format(count),
      maxLines: 1,
      style: TextStyles.numbersText(
        context,
      ).copyWith(fontSize: 10.sp, fontWeight: FontWeight.bold),
    );
    final labelText = Text(
      label,
      maxLines: 1,
      style: TextStyles.gfontsectionname(
        context,
      ).copyWith(fontSize: 9.5.sp, color: Theme.of(context).hintColor),
    );
    final icon = SizedBox(width: iconSize, height: iconSize, child: child);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => controller.tap(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: isCall
            ? [
                countText,
                SizedBox(width: 4.w),
                icon,
                SizedBox(width: 6.w),
                labelText,
              ]
            : [
                labelText,
                SizedBox(width: 6.w),
                icon,
                SizedBox(width: 4.w),
                countText,
              ],
      ),
    );
  }

  Widget _buildSingleIcon(
    BuildContext context, {
    int? count,
    String? label,
    required double iconSize,
    required Widget child,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: Offset(0, label != null ? -4.h : 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  SizedBox(width: iconSize, height: iconSize, child: child),
                  if (label != null)
                    Positioned(
                      bottom: -9.h,
                      child: Text(
                        label,
                        style: TextStyles.gfontsectionname(context).copyWith(
                          fontSize: 8.5.sp,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(width: 1.5.w),
              count == null
                  ? const SizedBox()
                  : Text(
                      intl.NumberFormat.decimalPattern('en_US').format(count),
                      style: TextStyles.numbersText(
                        context,
                      ).copyWith(fontSize: 10.sp, fontWeight: FontWeight.bold),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  // ✅ Updated: Build Share Text with Firebase Dynamic Links
  Future<String> _buildShareText(BuildContext context, Post post) async {
    final p = post.post;
    final u = post.user;
    final _fmt = intl.NumberFormat.decimalPattern('en_US');
    final userName = '${u?.firstName ?? ''} ${u?.lastName ?? ''}'.trim();
    final title =
        '${p?.carMake ?? ''} ${p?.carModel ?? ''} ${p?.carTrim ?? ''} ${p?.modelYear?.toInt() ?? ''}'
            .trim();
    final specs = [
      p?.fuel,
      p?.transmission,
      p?.driveSystem,
      p?.litters,
      p?.cylinder,
      p?.engineAspirated,
      p?.millageMill != null
          ? '${_fmt.format(p!.millageMill!.toInt())} Kms'
          : (p?.millageKm != null && p!.millageKm!.isNotEmpty
                ? p.millageKm
                : null),
    ].where((s) => s != null && s.isNotEmpty).join(' | ');
    final sellingPrice = p?.usedAndNew?.sellingPriceNumber;
    final exportPrice = p?.priceForExport;
    String priceText = '';
    if (sellingPrice != null && sellingPrice > 0) {
      priceText = '${_fmt.format(sellingPrice.toInt())} AED';
      final usdPrice = (exportPrice != null && exportPrice > 0)
          ? exportPrice
          : sellingPrice / 3.67;
      priceText += ' | ${_fmt.format(usdPrice.toInt())} USD';
    }

    final titleAndSpecs = [
      if (title.isNotEmpty) title,
      if (specs.isNotEmpty) specs,
    ].join(' | ');

    // ✅ App Link — opens the app directly if installed, otherwise sends
    // the recipient to the right store and then deep-links them in.
    final postLink = DeepLinkConstants.postDeepLink(p?.id?.toString() ?? '');

    final parts = <String>[
      if (userName.isNotEmpty) userName,
      '',
      if (titleAndSpecs.isNotEmpty) titleAndSpecs,
      '',
      if (priceText.isNotEmpty) priceText,
      '',
      S.of(context).checkThisPost,
      postLink,
    ];
    return parts.join('\n');
  }

  Future<void> _showShareBottomSheet(BuildContext context, Post post) async {
    final shareText = await _buildShareText(context, post);
    return showModalBottomSheet(
      context: context,
      builder: (BuildContext context) =>
          ShareDialog(content: shareText, isprofile: false),
    );
  }
}

class MoneyBagButton extends StatefulWidget {
  final double size;
  final VoidCallback onTap;
  const MoneyBagButton({super.key, required this.size, required this.onTap});

  @override
  State<MoneyBagButton> createState() => _MoneyBagButtonState();
}

class _MoneyBagButtonState extends State<MoneyBagButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/images/moneybag.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      color: _isPressed
          ? null // let the ShaderMask paint it instead
          : (Theme.of(context).brightness == Brightness.dark
                ? Colors.white70
                : Colors.black),
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: _isPressed
          ? ShaderMask(
              shaderCallback: (bounds) => GradientsManager.mainGoldGradient(
                context,
              ).createShader(bounds),
              blendMode: BlendMode.srcIn,
              child: image,
            )
          : image,
    );
  }
}

class AnimatedButtonController {
  VoidCallback? _trigger;
  void _attach(VoidCallback trigger) => _trigger = trigger;
  void tap() => _trigger?.call();
}
