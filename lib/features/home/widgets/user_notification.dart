import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/post/post_view.dart';
import 'package:damarota_new/features/post/widgets/PostViewCompact.dart';
import 'package:flutter/material.dart';
import 'package:damarota_new/features/home/widgets/notification_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/cache_helper.dart';
import '../../../core/helpers/skeleton_box.dart';
import '../../../core/routing/routes.dart';
import '../../../core/shared_constants.dart';
import '../../../injection.dart';
import '../../../core/networking/api_service.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/styles.dart';
import '../../../generated/assets.dart';
import '../../../generated/l10n.dart';
import '../../chat/models/chat_models.dart';
import '../screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen copy.dart';
import '../screens/damarota_page_screens/profile_subscriber_screen/add_screen/preview_post_screen.dart';
import '../screens/damarota_page_screens/profile_subscriber_screen/user_story/UserStoryViewScreen.dart';
import '../screens/main_screens_of_nav_bar/model/Notification_model.dart';
import '../screens/main_screens_of_nav_bar/model/Notification_repository.dart';

class UserNotification extends StatefulWidget {
  const UserNotification({
    super.key,
    this.isProfile = false,
    this.onUnreadCountChanged,
  });
  final bool isProfile;
  final void Function(int)? onUnreadCountChanged;

  @override
  State<UserNotification> createState() => UserNotificationState();
}

class UserNotificationState extends State<UserNotification> {
  late NotificationRepository _notificationRepo;
  List<NotificationModel> _notifications = [];
  bool _showUnreadOnly = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  static const int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();
  bool _useApi = false;

  @override
  void initState() {
    super.initState();
    _initializeRepository();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isLoadingMore || !_useApi) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 100) {
      _loadMoreNotifications();
    }
  }

  Future<void> _loadMoreNotifications() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final response = widget.isProfile
          ? await _notificationRepo.getUserNotificationsFromApi(
              page: _currentPage + 1,
              pageSize: _pageSize,
            )
          : await _notificationRepo.getGeneralNotificationsFromApi(
              isProfile: widget.isProfile,
              page: _currentPage + 1,
              pageSize: _pageSize,
            );

      final newItems = response.notifications;

      if (newItems.isNotEmpty) {
        final merged = [..._notifications, ...newItems];
        await _notificationRepo.saveNotifications(
          merged,
          isProfile: widget.isProfile,
        );
      }

      setState(() {
        _notifications.addAll(newItems);
        _currentPage = response.pagination.currentPage;
        _hasMore = response.pagination.hasMore;
        _isLoadingMore = false;
      });
      _notifyParent();
    } catch (_) {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _initializeRepository() async {
    if (CacheHelper.sharedPreferences == null) {
      await CacheHelper.init();
    }
    final ApiService? apiService = getIt.isRegistered<ApiService>()
        ? getIt<ApiService>()
        : null;
    _notificationRepo = NotificationRepository(CacheHelper.prefs, apiService);
    _useApi = apiService != null;

    print('🔍 [Notif] isProfile=${widget.isProfile} | useApi=$_useApi');

    if (_useApi) {
      final localNotifications = await _notificationRepo.getNotifications(
        isProfile: widget.isProfile,
      );

      print('🗄️ [Notif] Local cache count: ${localNotifications.length}');

      if (localNotifications.isNotEmpty) {
        setState(() {
          _notifications = localNotifications;
          _isLoading = false;
        });
        _notifyParent();
        await _loadNotificationsFromApi();
      } else {
        await _loadNotificationsFromApi();
        setState(() => _isLoading = false);
      }
    } else {
      await _loadNotifications();
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadNotificationsFromApi() async {
    try {
      print('🌐 [Notif] Calling API | isProfile=${widget.isProfile}');

      final response = widget.isProfile
          ? await _notificationRepo.getUserNotificationsFromApi(
              page: 1,
              pageSize: _pageSize,
            )
          : await _notificationRepo.getGeneralNotificationsFromApi(
              isProfile: false,
              page: 1,
              pageSize: _pageSize,
            );

      final freshNotifications = response.notifications;

      print('✅ [Notif] API returned ${freshNotifications.length} items');

      if (freshNotifications.isNotEmpty) {
        await _notificationRepo.saveNotifications(
          freshNotifications,
          isProfile: widget.isProfile,
        );
      }

      setState(() {
        _notifications = freshNotifications;
        _currentPage = response.pagination.currentPage;
        _hasMore = response.pagination.hasMore;
      });
      _notifyParent();
    } catch (e) {
      print('❌ [Notif] API failed: $e');
      final localNotifications = await _notificationRepo.getNotifications(
        isProfile: widget.isProfile,
      );
      setState(() {
        _notifications = localNotifications;
        _hasMore = false;
      });
      _notifyParent();
    }
  }

  Future<void> _loadNotifications() async {
    final notifications = await _notificationRepo.getNotifications(
      isProfile: widget.isProfile,
    );
    setState(() => _notifications = notifications);
    _notifyParent();
  }

  void toggleUnreadOnly() {
    setState(() => _showUnreadOnly = !_showUnreadOnly);
    _notifyParent();
  }

  Future<void> markAllAsRead() async {
    if (_useApi) {
      for (var n in _notifications) n.isRead = true;
      setState(() {});
      _notifyParent();
      return;
    }
    await _notificationRepo.markAllAsRead(isProfile: widget.isProfile);
    await _loadNotifications();
  }

  void _notifyParent() {
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    widget.onUnreadCountChanged?.call(unreadCount);
  }

  // ── Skeleton ─────────────────────────────────────────────────────
  Widget _buildNotificationSkeletons() {
    return ListView.builder(
      itemCount: 8,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      itemBuilder: (_, __) => Padding(
        // ✅ Same horizontal padding as NotificationWidget (8.w)
        padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 8.w),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: ColorsManager.lightGray(context).withValues(alpha: 0.4),
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SkeletonCircle(size: 42),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(
                      width: double.infinity,
                      height: 13.h,
                      borderRadius: 6,
                    ),
                    SizedBox(height: 6.h),
                    SkeletonBox(width: 180.w, height: 11.h, borderRadius: 6),
                    SizedBox(height: 6.h),
                    SkeletonBox(width: 80.w, height: 9.h, borderRadius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFD2B095),
                  Color(0xFFB49076),
                  Color(0xFFA67F62),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA67F62).withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 32.sp,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 18.h),
          Text(
            // ✅ Localized
            _showUnreadOnly
                ? S.of(context).noUnreadNotifications
                : S.of(context).noNotificationsYet,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontFamily: 'Jannah',
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            // ✅ Localized
            S.of(context).notificationsWillAppearHere,
            style: TextStyle(
              fontSize: 13.sp,
              color: ColorsManager.secondaryText(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar({bool showSort = true}) {
    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      leading: InkWell(
        onTap: () => Navigator.pop(context),
        child: Icon(
          Icons.arrow_back_ios_new,
          color: Theme.of(context).textTheme.bodyLarge!.color,
          size: 20,
        ),
      ),
      title: const DamarotaAppBarLogo(),
      centerTitle: false,
      titleSpacing: -5.w,
      automaticallyImplyLeading: false,
      leadingWidth: 30.w,
      actions: [
        if (showSort)
          IconButton(
            onPressed: showSortBottomSheet,
            icon: Image.asset(
              Assets.imagesSort,
              height: 26.h,
              width: 26.w,
              color: Theme.of(context).textTheme.bodyLarge!.color,
            ),
          ),
      ],
    );
  }

  /// Handles notification tap: marks as read AND navigates to appropriate screen
  Future<void> _handleNotificationTap(NotificationModel notification) async {
    if (!notification.isRead) {
      try {
        await _notificationRepo.markAsRead(notification.id);
      } catch (_) {}
      notification.isRead = true;
      setState(() {});
      _notifyParent();
    }

    if (!mounted) return;

    // ✅ FIX: لو الإشعار جاي من نفس اليوزر الحالي، روح لبروفايله الشخصي
    // (Routes.profileScreen) بدل صفحة زيارة البروفايل (visitedProfileScreen)
    void goToSenderProfile() {
      final senderId = notification.senderId?.trim();
      final currentUid = uId?.trim();

      if (senderId == null || senderId.isEmpty) {
        return; // مفيش حد نروحله، متعملش navigation أصلاً
      }

      if (senderId == currentUid) {
        Navigator.pushNamed(context, Routes.profileScreen);
        return;
      }

      // ✅ FIX: لو الإشعار نوعه new_member وفيه كلمة "follower" جوه الـ message،
      // ده معناه إن الشخص انضم كـ follower مش subscriber، فالانتقال يكون
      // لصفحة VisitedFollowerScreen (VisitorFollowerDetails) بدل visitedProfileScreen.
      final isFollowerNotification =
          notification.actionType == 'new_member' &&
          notification.body.toLowerCase().contains('follower');

      if (isFollowerNotification) {
        Navigator.pushNamed(
          context,
          Routes.visitedFollowerScreen,
          arguments: {
            'visitorId': uId ?? '',
            'profileUserId': senderId,
            'profileusername': notification.title,
          },
        );
      } else {
        Navigator.pushNamed(
          context,
          Routes.visitedProfileScreen,
          arguments: {
            'visitorId': uId ?? '',
            'profileUserId': senderId,
            'profileusername': notification.title,
          },
        );
      }
    }

    switch (notification.actionType) {
      // ── منشور (Post) ──────────────────────────────
      case 'new_post':
      case 'mention_on_post':
      case 'comment_on_post': // not a real backend value, harmless
      case 'like_on_post':
      case 'whatsapp_on_post':
      case 'call_on_post':
      case 'save_post': // ✅ NEW
      case 'share_post': // ✅ NEW
        if (notification.contentId != null) {
          _showTypeBottomSheet(
            PreviewPostScreenCopy(postId: notification.contentId, userId: uId),
          );
        }
        break;

      case 'new_turbo':
        _handleTurboTap(notification);
        break;

      // ── فلاش (Story) — تفاعل على استوري الشخص نفسه ──
      case 'like_on_story':
      case 'beep_on_story':
      case 'call_on_story': // ✅ NEW
      case 'whatsapp_on_story': // ✅ NEW
      case 'mention_on_story': // not a real backend value, harmless
        _openStoryOrShowExpired(
          ownerUserId: uId ?? '',
          storyId: notification.contentId,
          timestamp: notification.timestamp,
        );
        break;

      // ── فلاش (Story) — someone shared it / new story from someone you follow ──
      case 'share_story': // ✅ NEW
      case 'new_flash':
      case 'new_story': // not a real backend value, harmless
        if (notification.senderId != null) {
          _openStoryOrShowExpired(
            ownerUserId: notification.senderId!,
            storyId: notification.contentId,
            timestamp: notification.timestamp,
          );
        }
        break;

      // ── تريند (Reel) ─────────────────────────────────────
      case 'new_trend':
      case 'new_reel': // not a real backend value, harmless
        if (notification.contentId != null) {
          _openReelOrShowExpired(
            userId: notification.senderId ?? '',
            reelId: notification.contentId,
            timestamp: notification.timestamp,
          );
        }
        break;

      // ── رسالة شات ────────────────────────────────────────
      case 'ChatMessage':
        if (notification.senderId != null &&
            notification.senderId!.isNotEmpty) {
          final chatUser = ChatUser(
            id: notification.senderId!,
            userName: notification.title.isNotEmpty
                ? notification.title
                : S.of(context).unknownSender,
            email: '',
            isOnline: false,
            profilePicture: notification.imageUrl,
          );
          Navigator.pushNamed(
            context,
            Routes.chatConversationScreen,
            arguments: chatUser,
          );
        }
        break;

      // ── فولور / متابعة ──────────────────────────
      case 'follow': // ✅ NEW — this is the actual backend value
      case 'new_member':
      case 'new_follower': // not a real backend value, harmless
      case 'follow_request': // not a real backend value, harmless
        goToSenderProfile();
        break;

      // ── إبلاغ عن منشور ────────────────────────
      case 'report_on_post': // ✅ backend has this, but it's a moderation
        // event, not something meant to open a
        // screen for the recipient — flag below
        goToSenderProfile();
        break;

      default:
        goToSenderProfile();
        break;
    }
  }

  void _openStoryOrShowExpired({
    required String ownerUserId,
    required int? storyId,
    required DateTime timestamp,
  }) {
    if (ownerUserId.isEmpty) return;

    if (_isExpired(timestamp)) {
      Constants.showToast(
        msg: S.of(context).flashNoLongerAvailable,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    _showTypeBottomSheet(
      UserStoryViewScreen(
        userId: ownerUserId,
        initialStoryId: storyId, // requires the fix from my previous message
        isvisitor: ownerUserId != uId,
      ),
    );
  }

  bool _isExpired(DateTime createdAt) =>
      DateTime.now().difference(createdAt).inHours >= 24;

  void _handleTurboTap(NotificationModel notification) {
    if (_isExpired(notification.timestamp)) {
      Constants.showToast(
        msg: S.of(context).flashNoLongerAvailable,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }
    if (notification.contentId != null) {
      _showTypeBottomSheet(
        PreviewPostScreenCopy(postId: notification.contentId, userId: uId),
      );
    }
  }

  void _showTypeBottomSheet(Widget child) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => child,
      ),
    );
  }

  void _openReelOrShowExpired({
    required String userId,
    required int? reelId,
    required DateTime timestamp,
  }) {
    if (_isExpired(timestamp)) {
      Constants.showToast(
        msg: S
            .of(context)
            .flashNoLongerAvailable, // consider a separate "reelNoLongerAvailable" string
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }
    Navigator.pushNamed(
      context,
      Routes.getAllStories, // ⚠️ see note below — this looks wrong for reels
      arguments: {
        'subcatid': 0,
        'userid': userId,
        'initialStoryIndex': 0,
        'businessGate': 'General',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: widget.isProfile ? _buildAppBar(showSort: false) : null,
        body: _buildNotificationSkeletons(),
      );
    }

    final filteredNotifications = _showUnreadOnly
        ? _notifications.where((n) => !n.isRead).toList()
        : _notifications;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: widget.isProfile ? _buildAppBar() : null,
      body: filteredNotifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              controller: _scrollController,
              // ✅ Same padding as public notifications list
              padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
              itemCount:
                  filteredNotifications.length + (_isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= filteredNotifications.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Center(
                      child: SizedBox(
                        width: 24.w,
                        height: 24.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            ColorsManager.deepGold(context),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final notification = filteredNotifications[index];
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isProfile ? 8.w : 0,
                  ),
                  child: NotificationWidget(
                    notification: notification,
                    onTap: () => _handleNotificationTap(notification),
                  ),
                );
              },
            ),
    );
  }

  void showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                decoration: BoxDecoration(
                  color: ColorsManager.lightGray(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  // ✅ Localized
                  S.of(context).sortList,
                  style: TextStyles.font18BlackBold(context),
                ),
              ),
              _buildSortTile(
                context,
                icon: Icons.mark_email_unread_outlined,
                // ✅ Localized
                label: S.of(context).unRead,
                onTap: () {
                  Navigator.pop(context);
                  toggleUnreadOnly();
                },
              ),
              _buildSortTile(
                context,
                icon: Icons.select_all_rounded,
                // ✅ Localized
                label: S.of(context).selectAll,
                onTap: () => Navigator.pop(context),
              ),
              _buildSortTile(
                context,
                icon: Icons.done_all_rounded,
                // ✅ Localized
                label: S.of(context).readAll,
                onTap: () {
                  Navigator.pop(context);
                  markAllAsRead();
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 12.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: ColorsManager.softGold(context).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: ColorsManager.softGold(context).withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFB49076), size: 20.sp),
            SizedBox(width: 12.w),
            Text(label, style: TextStyles.font13BlackBold(context)),
          ],
        ),
      ),
    );
  }
}
