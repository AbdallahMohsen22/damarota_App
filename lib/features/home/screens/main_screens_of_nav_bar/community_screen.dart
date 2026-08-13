import 'dart:io';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_states.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../core/helpers/skeleton_box.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/shared_constants.dart';
import '../../../../core/widgets/app_text_booton.dart';
import '../../../../core/widgets/reusableborderedimage.dart';
import '../../../../generated/assets.dart';
import '../../../follow/follow_cuibt.dart';
import '../../../get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
import '../../../get_all_subscribers/cuibt/all_subscriber_state.dart';
import '../../../get_all_subscribers/model/community_model.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

enum SortOption { alphabetical, followingStatus }

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool get _showSubscribersTab => !Platform.isIOS;
  int get _tabCount => _showSubscribersTab ? 2 : 1;

  ////////////
  List<Follower> filteredFollowers = [];
  List<Subscriber> filteredSubscribers = [];
  SortOption currentSortOption = SortOption.alphabetical;
  bool _isVoiceFilterActive = false;
  bool _isSortFilterActive = false;

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                S.of(context).sortOptions,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 10),
              // ✅ FIX: Theme-aware divider
              Divider(color: Theme.of(context).dividerColor),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: Text(S.of(context).sortAlphabetically),
                onTap: () {
                  setState(() => currentSortOption = SortOption.alphabetical);
                  applySort(false);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_add_alt_1),
                title: Text(S.of(context).sortByFollowingStatus),
                onTap: () {
                  setState(
                    () => currentSortOption = SortOption.followingStatus,
                  );
                  applySort(false);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.clear),
                title: Text(S.of(context).clearSort),
                onTap: () {
                  setState(() {
                    currentSortOption =
                        SortOption.alphabetical; // إعادة الوضع الافتراضي
                    _isSortFilterActive = false; // إلغاء تفعيل أي فلتر فرز
                  });
                  applySort(true); // تطبيق الفرز على الوضع الافتراضي (أبجدي)
                  Navigator.pop(context); // إغلاق البوتوم شيت
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void applySort(bool isclear) {
    final cubit = context.read<SubscriberFollowerCubit>();
    setState(() {
      if (_tabController.index == 0) {
        // Sort Followers
        if (currentSortOption == SortOption.alphabetical) {
          cubit.followers.sort(
            (a, b) => (a.firstName ?? '').toLowerCase().compareTo(
              (b.firstName ?? '').toLowerCase(),
            ),
          );
        } else if (currentSortOption == SortOption.followingStatus) {
          cubit.followers.sort((a, b) {
            final aFollows = a.follows ?? false;
            final bFollows = b.follows ?? false;
            if (aFollows == bFollows) return 0;
            return aFollows ? -1 : 1; // Following users first
          });
        }
      } else {
        // Sort Subscribers
        if (currentSortOption == SortOption.alphabetical) {
          cubit.subscribers.sort(
            (a, b) => (a.firstName ?? '').toLowerCase().compareTo(
              (b.firstName ?? '').toLowerCase(),
            ),
          );
        } else if (currentSortOption == SortOption.followingStatus) {
          cubit.subscribers.sort((a, b) {
            final aFollows = a.follows ?? false;
            final bFollows = b.follows ?? false;
            if (aFollows == bFollows) return 0;
            return aFollows ? -1 : 1;
          });
        }
      }
    });
    _isSortFilterActive = !isclear;
  }

  void applyVoiceFilter(String query) {
    final cubit = context.read<SubscriberFollowerCubit>();
    final clean = normalize(cleanQuery(query));
    final queryWords = clean
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    setState(() {
      if (_tabController.index == 0) {
        // فلترة المتابعين
        filteredFollowers = cubit.followers.where((follower) {
          final fields = [
            follower.firstName,
            follower.lastName,
            follower.userName,
          ].whereType<String>().map(normalize).toList();

          return queryWords.every(
            (word) => fields.any((field) => field.contains(word)),
          );
        }).toList();
      } else {
        // فلترة المشتركين
        filteredSubscribers = cubit.subscribers.where((subscriber) {
          final fields = [
            subscriber.firstName,
            subscriber.lastName,
            subscriber.userName,
          ].whereType<String>().map(normalize).toList();

          return queryWords.every(
            (word) => fields.any((field) => field.contains(word)),
          );
        }).toList();
      }
    });
    _isVoiceFilterActive = true;
  }

  String normalize(String input) {
    return input
        .replaceAll(
          RegExp(r'[^\u0621-\u064Aa-zA-Z0-9 ]'),
          '',
        ) // أبقي فقط الحروف العربية والإنجليزية
        .replaceAll(RegExp(r'\s+'), ' ') // توحيد المسافات
        .toLowerCase()
        .trim();
  }

  String cleanQuery(String q) {
    final stopWords = [
      'ابحث',
      'عن',
      'وين',
      'فين',
      'لو',
      'سمحت',
      'دور',
      'please',
    ];
    return q
        .split(' ')
        .where((word) => !stopWords.contains(word.toLowerCase()))
        .join(' ');
  }

  void _resetVoiceFilter() {
    setState(() {
      _spokenText = S.of(context).tapMicrophoneToStart;
      filteredFollowers.clear();
      filteredSubscribers.clear();
      _isVoiceFilterActive = false;
    });
  }
  //////////////

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    final cubit = context.read<SubscriberFollowerCubit>();
    if (uId != null) cubit.getMyFollowing(uId!);
    final followCubit = context.read<FollowCubit>();

    // Initialize the TabController
    _tabController = TabController(length: _tabCount, vsync: this);
    _spokenText = ''; // will be set in didChangeDependencies from S
    _tabController.addListener(() {
      if (_tabController.index == 0) {
        // Fetch followers when the Followers tab is selected
        context.read<SubscriberFollowerCubit>().getAllFollowers(uId ?? "");
      } else if (_showSubscribersTab && _tabController.index == 1) {
        // Fetch subscribers when the Subscribers tab is selected
        context.read<SubscriberFollowerCubit>().getAllSubscribers(uId ?? "");
      }
    });

    // Fetch the initial data (Followers or Subscribers based on the default tab)
    // if (_tabController.index == 0) {
    //   context.read<SubscriberFollowerCubit>().getAllFollowers(uId ?? "");
    // } else {
    //   context.read<SubscriberFollowerCubit>().getAllSubscribers(uId ?? "");
    // }
    context.read<SubscriberFollowerCubit>().getAllFollowers(uId ?? "");
    if (_showSubscribersTab) {
      context.read<SubscriberFollowerCubit>().getAllSubscribers(uId ?? "");
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_spokenText.isEmpty) {
      _spokenText = S.of(context).tapMicrophoneToStart;
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _speech.cancel();
    _tabController.dispose(); // Dispose of the TabController
    super.dispose();
  }

  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  late String _spokenText;
  void _initializeSpeech() {
    _speech = stt.SpeechToText();
  }

  void _startListening() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) => print("Status: $status"),
        onError: (error) => print("Error: $error"),
      );
      if (available) {
        setState(() {
          _isListening = true;
        });
        _speech.listen(
          localeId: 'en_US', // اللغة الانجليزية
          onResult: (result) {
            setState(() {
              _spokenText = result.recognizedWords;
              applyVoiceFilter(_spokenText);
            });
          },
        );
      } else {
        print("Speech recognition not available.");
      }
    } catch (e) {
      print("Speech initialization failed: $e");
    }
  }

  void _stopListening() {
    setState(() {
      _isListening = false;
    });
    _speech.stop();
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  // ── SKELETON: user tile placeholder ──────────────────────────
  Widget _buildUserTileSkeleton() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 6.0.h),
      child: Row(
        children: [
          const SkeletonCircle(size: 40),
          SizedBox(width: 10.w),
          Expanded(
            child: SkeletonBox(
              width: double.infinity,
              height: 14.h,
              borderRadius: 6,
            ),
          ),
          SizedBox(width: 8.w),
          SkeletonBox(width: 110.w, height: 38.h, borderRadius: 8),
        ],
      ),
    );
  }

  // ── SKELETON: full list of user tile placeholders ─────────────
  Widget _buildUserListSkeletons() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 20,
      itemBuilder: (_, __) => _buildUserTileSkeleton(),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);
    final tabs = <Widget>[
      BlocBuilder<SubscriberFollowerCubit, SubscriberState>(
        builder: (context, state) {
          final cubit = context.read<SubscriberFollowerCubit>();
          final followersCount = cubit.totalFollowers > 0
              ? cubit.totalFollowers
              : cubit.followers.length;
          return Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_outlined),
                horizontalSpace(3),
                Flexible(
                  child: Text(
                    S
                        .of(context)
                        .followersWithCount(_formatCount(followersCount)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ];
    final tabViews = <Widget>[
      BlocConsumer<SubscriberFollowerCubit, SubscriberState>(
        listener: (context, state) {
          if (state is FollowerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.error,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<SubscriberFollowerCubit>();
          // ✅ FIX: check the cubit's own loading flag instead of the last
          // emitted state — this Cubit shares one state stream between
          // Followers/Subscribers/MyFollowing, so "state is FollowerLoading"
          // reflects whichever of the three finished last, not whether
          // followers specifically are still loading.
          if (cubit.isFollowersLoading && cubit.followers.isEmpty) {
            return _buildUserListSkeletons();
          }
          return _buildFollowersContent(cubit.followers, context);
        },
      ),
    ];

    if (_showSubscribersTab) {
      tabs.add(
        BlocBuilder<SubscriberFollowerCubit, SubscriberState>(
          builder: (context, state) {
            final cubit = context.read<SubscriberFollowerCubit>();
            final subscribersCount = cubit.totalSubscribers > 0
                ? cubit.totalSubscribers
                : cubit.subscribers.length;
            return Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.group),
                  horizontalSpace(3),
                  Flexible(
                    child: Text(
                      S
                          .of(context)
                          .subscribersWithCount(_formatCount(subscribersCount)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      tabViews.add(
        BlocConsumer<SubscriberFollowerCubit, SubscriberState>(
          listener: (context, state) {
            if (state is SubscriberError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.error,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<SubscriberFollowerCubit>();
            // ✅ FIX: same reasoning as the followers tab above.
            if (cubit.isSubscribersLoading && cubit.subscribers.isEmpty) {
              return _buildUserListSkeletons();
            }
            return _buildSubscribersContent(cubit.subscribers, context);
          },
        ),
      );
    }

    // ✅ FIX: CommunityScreen lives inside an IndexedStack (built once in
    // AppCubit's constructor), so initState only ever runs one time in the
    // app's lifetime. Without this listener, a newly gained follower or
    // subscriber never shows up because getAllFollowers/getAllSubscribers
    // never get called again after the very first visit. This re-fetches
    // (cache-instant + background API refresh) every time the bottom nav
    // switches back to the Community tab (index 1 in AppCubit.screens).
    return BlocListener<AppCubit, AppStates>(
      listenWhen: (previous, current) => current is ChangeBottomNavBarState,
      listener: (context, state) {
        if (context.read<AppCubit>().currentIndex == 1) {
          context.read<SubscriberFollowerCubit>().getAllFollowers(uId ?? "");
          if (_showSubscribersTab) {
            context.read<SubscriberFollowerCubit>().getAllSubscribers(
              uId ?? "",
            );
          }
        }
      },
      child: DefaultTabController(
        length: _tabCount,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: <Widget>[
                // Top App Bar Row
                Row(
                  children: [
                    InkWell(
                      child: Image.asset(
                        Assets.imagesSort,
                        height: 30.h,
                        width: 30.w,
                        color: _isSortFilterActive
                            ? ColorsManager.deepGold(context)
                            : Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                      onTap: _showSortOptions,
                    ),
                    const Spacer(),
                    const DamarotaAppBarfullLogo(withouttext: true),
                    const Spacer(),
                    InkWell(
                      child: Image.asset(
                        'assets/images/voice_t.png',
                        height: 30.h,
                        width: 30.w,
                        color: _isVoiceFilterActive
                            ? ColorsManager.deepGold(context)
                            : Theme.of(context).textTheme.bodyLarge!.color,
                      ),
                      onTap: () {
                        if (_isVoiceFilterActive) {
                          _resetVoiceFilter();
                          return;
                        }

                        _spokenText = "Tap the microphone to start talking...";
                        _startListening(); // يبدأ الاستماع مباشرة

                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Theme.of(
                            context,
                          ).scaffoldBackgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16.r),
                            ),
                          ),
                          builder: (BuildContext context) {
                            return StatefulBuilder(
                              builder: (BuildContext context, StateSetter setModalState) {
                                return Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        S.of(context).voiceSearch,
                                        style: TextStyle(
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.bold,
                                          // ✅ FIX: Theme-aware title color
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        _spokenText,
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          // ✅ FIX: Theme-aware text color
                                          color:
                                              Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.grey[400]
                                              : Colors.grey,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 16.h),

                                      // زر المايك
                                      InkWell(
                                        onTap: () {
                                          if (_isListening) {
                                            _stopListening();
                                          } else {
                                            _startListening();
                                          }
                                          setModalState(() {
                                            _isListening = !_isListening;
                                          });
                                        },
                                        child: Image.asset(
                                          Assets.imagesVoiceSearch,
                                          height: 200.h,
                                          width: 200.w,
                                          // ✅ FIX: Theme-aware icon color
                                          color:
                                              Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.white70
                                              : Colors.black,
                                        ),
                                      ),

                                      SizedBox(height: 16.h),

                                      // أزرار Clear و Search
                                      Row(
                                        children: [
                                          Expanded(
                                            child: AppTextButton(
                                              buttonHeight: 40.h,
                                              buttonWidth: 40.w,

                                              // ✅ FIX: Theme-aware button background
                                              backgroundColor:
                                                  Theme.of(
                                                        context,
                                                      ).brightness ==
                                                      Brightness.dark
                                                  ? Colors.grey[800]!
                                                  : Colors.black,
                                              buttonText: S
                                                  .of(context)
                                                  .clearSort,
                                              textStyle:
                                                  TextStyles.font16WhiteSemiBold(
                                                    context,
                                                  ),
                                              onPressed: () {
                                                setModalState(() {
                                                  _spokenText = S
                                                      .of(context)
                                                      .tapMicrophoneToStart;
                                                  filteredFollowers.clear();
                                                  filteredSubscribers.clear();
                                                  _isVoiceFilterActive = false;
                                                });
                                              },
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          Expanded(
                                            child: AppTextButton(
                                              buttonHeight: 40.h,
                                              buttonWidth: 40.w,

                                              // ✅ FIX: Theme-aware button background
                                              backgroundColor:
                                                  Theme.of(
                                                        context,
                                                      ).brightness ==
                                                      Brightness.dark
                                                  ? Colors.grey[800]!
                                                  : Colors.black,
                                              buttonText: S.of(context).search,
                                              textStyle:
                                                  TextStyles.font16WhiteSemiBold(
                                                    context,
                                                  ),
                                              onPressed: () {
                                                applyVoiceFilter(_spokenText);
                                                Navigator.pop(
                                                  context,
                                                ); // إغلاق البوتوم شيت
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 16.h),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
                verticalSpace(5),
                // Tab Bar
                TabBar(
                  controller: _tabController,
                  labelColor: ColorsManager.deepGold(context),
                  isScrollable: false,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicatorColor: Colors.transparent,
                  unselectedLabelColor: Theme.of(
                    context,
                  ).textTheme.bodyLarge!.color,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.0.sp,
                    fontFamily: "Jannah",
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.0.sp,
                    fontFamily: "Jannah",
                  ),
                  tabs: tabs,
                ),
                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: tabViews,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFollowersContent(
    List<Follower> followers,
    BuildContext context,
  ) {
    if (uId == null) return const SizedBox.shrink();
    final followCubit = context.read<FollowCubit>();
    final subscriberCubit = context.read<SubscriberFollowerCubit>();

    // تأكد من تهيئة حالة الكيوبت
    followCubit.initializeFromAllFollowers(
      followers,
      uId!,
      subscriberCubit.myFollowing
          .map(
            (f) => Follower(
              id: f.id,
              firstName: f.firstName,
              lastName: f.lastName,
              userName: f.userName,
              imageLogo: f.imageLogo,
            ),
          )
          .toList(),
    );

    final listToShow = _spokenText != S.of(context).tapMicrophoneToStart
        ? filteredFollowers
        : followers;

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      cacheExtent: 500,
      itemCount: listToShow.length,
      itemBuilder: (context, index) {
        final follower = listToShow[index];

        if (uId! == follower.id) return const SizedBox.shrink();

        return BlocBuilder<FollowCubit, Map<String, FollowState>>(
          buildWhen: (prev, curr) => prev[follower.id] != curr[follower.id],
          builder: (context, state) {
            final followState = state[follower.id];
            final isFollowing = followState?.isFollowing ?? false;

            return buildUserTile(
              context,
              userid: follower.id!,
              imageLogo: follower.imageLogo!,
              name: "${follower.firstName ?? ''} ${follower.lastName ?? ''}",
              isfollower: true,
              buttonLabel: isFollowing
                  ? S.of(context).unFriend
                  : S.of(context).addFriend,
              onPressed: () {
                context.read<FollowCubit>().toggleFollow(uId!, follower.id!);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSubscribersContent(
    List<Subscriber> subscribers,
    BuildContext context,
  ) {
    if (uId == null) return const SizedBox.shrink();
    final followCubit = context.read<FollowCubit>();
    final subscriberCubit = context.read<SubscriberFollowerCubit>();

    // 🛠️ التهيئة الصحيحة لحالة المتابعة للمشتركين
    followCubit.initializeFromAllSubscribers(
      subscribers,
      uId!,
      subscriberCubit.myFollowing
          .map(
            (f) => Subscriber(
              id: f.id,
              firstName: f.firstName,
              lastName: f.lastName,
              userName: f.userName,
              imageLogo: f.imageLogo,
            ),
          )
          .toList(),
    );

    final listToShow = _spokenText != S.of(context).tapMicrophoneToStart
        ? filteredSubscribers
        : subscribers;

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      cacheExtent: 500,
      itemCount: listToShow.length,
      itemBuilder: (context, index) {
        final subscriber = listToShow[index];

        if (uId! == subscriber.id) return const SizedBox.shrink();

        return BlocBuilder<FollowCubit, Map<String, FollowState>>(
          buildWhen: (prev, curr) => prev[subscriber.id] != curr[subscriber.id],
          builder: (context, state) {
            final followState = state[subscriber.id];
            final isFollowing = followState?.isFollowing ?? false;

            return buildUserTile(
              context,
              userid: subscriber.id!,
              imageLogo: subscriber.imageLogo!,
              name:
                  "${subscriber.firstName ?? ''} ${subscriber.lastName ?? ''}",
              buttonLabel: isFollowing
                  ? S.of(context).unfollow
                  : S.of(context).follow,
              isfollower: false,
              onPressed: () {
                context.read<FollowCubit>().toggleFollow(uId!, subscriber.id!);
              },
            );
          },
        );
      },
    );
  }

  // Helper widget for user tile
  Widget buildUserTile(
    BuildContext context, {
    required String imageLogo,
    required String name,
    required String buttonLabel,
    required void Function()? onPressed,
    required bool isfollower,
    required String userid,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 2.0.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => handleNavigation(isfollower, userid),
            child: ReusableBorderedImage(
              imageUrl: "${ApiConstants.imageApi}$imageLogo",
              size: 40,
            ),
          ),
          SizedBox(width: 10.0.w),
          Expanded(
            child: GestureDetector(
              onTap: () => handleNavigation(isfollower, userid),
              child: Text(
                name,
                style: TextStyles.font15BlackBold(context),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),
          Container(
            width: 110,
            height: 38,
            decoration: BoxDecoration(
              gradient: GradientsManager.mainGoldGradient(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: onPressed ?? () {},
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  buttonLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    // ✅ FIX: Theme-aware button text color for contrast on gold gradient
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.black
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void handleNavigation(bool isfollower, String profileUserId) {
    if (uId != profileUserId) {
      if (isfollower) {
        Navigator.pushNamed(
          context,
          Routes.visitedFollowerScreen,
          arguments: {
            'visitorId': uId!,
            'profileUserId': profileUserId,
            // لا نرسل profileusername أبداً
          },
        );
      } else {
        Navigator.pushNamed(
          context,
          Routes.visitedProfileScreen,
          arguments: {
            'visitorId': uId!,
            'profileUserId': profileUserId,
            // لا نرسل profileusername أبداً
          },
        );
      }
    } else {
      Constants.showToast(msg: S.of(context).manageProfileFromSettings);
    }
  }
}
