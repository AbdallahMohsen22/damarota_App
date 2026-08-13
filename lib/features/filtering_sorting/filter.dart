import 'package:damarota_new/core/helpers/custome_loader.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/filtering_sorting/sort_filter_variable.dart';
import 'package:damarota_new/features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/widget/sort_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/theming/gradientscolor.dart';
import '../../core/widgets/damarota_logo.dart';
import '../post/cubit/post_thumbnail_cubit.dart';
import '../post/model/post_model.dart';
import '../post/post_view.dart';
import '../sub_categories/sub_category_screen.dart';
import 'cubit/sorrting_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';

class Filter extends StatefulWidget {
  const Filter({super.key});

  @override
  State<Filter> createState() => _FilterState();
}

class _FilterState extends State<Filter> {
  bool get _isRental => sortMiancat == 2;

  @override
  void initState() {
    super.initState();
    // FIX: previously only the 3 local sort toggles were cleared via
    // "Clear" — everything else (make/model/body/price range/etc.) was
    // a persistent global that silently carried over between sessions,
    // producing unexpectedly narrow/empty/odd result sets.
    resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SortingCubits(),
      child: BlocConsumer<SortingCubits, SortingStates>(
        listener: (context, state) {},
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          SortingCubits cubit = SortingCubits.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              centerTitle: false,
              titleSpacing: 10.w,
              automaticallyImplyLeading: false,
              title: const DamarotaAppBarLogo(),
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: 18.w),
                  child: Text(
                    S.of(context).sortOptions,
                    style: TextStyles.font16BlackBold(context),
                  ),
                ),
                horizontalSpace(2),
              ],
            ),
            bottomNavigationBar: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 20.h),
              child: Row(
                children: [
                  Expanded(
                    // 👈 بدل width: context.width * 0.4
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          sortPrice = null;
                          sortKilo = null;
                          sortYear = null;
                          sortDate = null;
                          cubit.postList = null;
                        });
                        cubit.sortFilterAllField();
                      },
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: ColorsManager.deepGold(context),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            S.of(context).clear,
                            style: TextStyles.font13BlackBold(context),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 12.w,
                  ), // 👈 مسافة صريحة بدل الاعتماد على العرض النسبي
                  Expanded(
                    // 👈 بدل width: context.width * 0.4
                    child: InkWell(
                      // 🔽 FIX: this used to call `cubit.sortFilterAllField()`
                      // again here, on top of the identical call that already
                      // ran the moment the person tapped "high to low" /
                      // "low to high" in _buildSortSection below. That meant
                      // every "Show Results" tap re-hit the API a second time
                      // for no reason — the results (and the count shown on
                      // this very button) are already sitting in
                      // `cubit.postList` from that first call, so we just
                      // reuse them instead of fetching again.
                      onTap: () {
                        final List<Post> filteredPosts = cubit.postList ?? [];

                        if (filteredPosts.isEmpty) {
                          Constants.showToast(
                            msg: S.of(context).noResultsToShow,
                          );
                          return;
                        }

                        Navigator.pop(context, filteredPosts);
                      },
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: GradientsManager.mainGoldGradient(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: state is PostsLoading
                              ? const Loader()
                              : Text(
                                  S
                                      .of(context)
                                      .showResultsWithCount(
                                        cubit.postList?.length ?? 0,
                                      ),
                                  style: TextStyles.font13WhiteBold(context),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0.w),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSortSection(cubit, state),
                    verticalSpace(10.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortSection(SortingCubits cubit, SortingStates state) {
    Widget sortRow(
      String label,
      bool? sortValue,
      ValueChanged<bool> onSort, {
      String? lowLabel,
      String? highLabel,
    }) {
      return Container(
        padding: EdgeInsets.all(12.w),
        width: context.width,
        decoration: BoxDecoration(
          color: ColorsManager.moreLightGray(context),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          children: [
            SizedBox(
              width: context.width * 0.3,
              child: Text(label, style: TextStyles.font14BlackBold(context)),
            ),
            const Spacer(),
            state is PostsLoading
                ? const Loader()
                : SortButton(
                    fun: () async {
                      onSort(false);
                      await cubit.sortFilterAllField();
                    },
                    lowToHigh: false,
                    isSelected: sortValue == false,
                    lowLabel: lowLabel,
                    highLabel: highLabel,
                    isLoading: state is PostsLoading,
                  ),
            const Spacer(),
            state is PostsLoading
                ? const Loader()
                : SortButton(
                    fun: () async {
                      onSort(true);
                      await cubit.sortFilterAllField();
                    },
                    lowToHigh: true,
                    isSelected: sortValue == true,
                    lowLabel: lowLabel,
                    highLabel: highLabel,
                    isLoading: state is PostsLoading,
                  ),
            const Spacer(),
          ],
        ),
      );
    }

    return Column(
      children: [
        sortRow(
          S.of(context).price,
          sortPrice,
          (v) => setState(() => sortPrice = v),
        ),
        verticalSpace(6),
        if (!_isRental && sortConditionMotor != 'New') ...[
          sortRow(
            S.of(context).kiloMetres,
            sortKilo,
            (v) => setState(() => sortKilo = v),
          ),
          verticalSpace(6),
        ],
        sortRow(
          S.of(context).modelYear,
          sortYear,
          (v) => setState(() => sortYear = v),
        ),
        verticalSpace(6),
        sortRow(
          S.of(context).datePosting,
          sortDate,
          (v) => setState(() => sortDate = v),
          lowLabel: S.of(context).newToOld,
          highLabel: S.of(context).oldToNew,
        ),
      ],
    );
  }
}

class FilteredPostsScreen extends StatelessWidget {
  final List<Post> filteredPosts;
  final String filterType;
  final String filterCondition;

  const FilteredPostsScreen({
    super.key,
    required this.filteredPosts,
    required this.filterType,
    required this.filterCondition,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).filteredLabel(filterType, filterCondition)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        itemCount: filteredPosts.length,
        itemBuilder: (context, index) {
          return BlocProvider(
            create: (_) => PostThumbnailCubit(dio),
            child: PostView(
              index: index,
              listLenth: filteredPosts.length,
              postModel: filteredPosts[index],
              postsToShow: filteredPosts,
            ),
          );
        },
      ),
    );
  }
}
