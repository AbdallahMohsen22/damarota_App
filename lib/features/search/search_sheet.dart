import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/features/carMake/carMake_model.dart';
import 'package:damarota_new/features/carMake/carMake_service.dart';
import 'package:damarota_new/features/carModel/carModel_service.dart';
import 'package:damarota_new/features/carTrim/carTrim_service.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/search/search_cubit.dart';
import 'package:damarota_new/features/search/search_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:damarota_new/generated/l10n.dart';

/// Call this from MotorZone AppBar.
/// [businessGate] and [conditionMotor] reflect the currently active tab.
/// [onResults] receives the posts list to inject into MotorZoneCubit.
void showSearchSheet({
  required BuildContext context,
  required String businessGate,
  required String conditionMotor,
  required void Function(List<Post> results) onResults,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => SearchCubit(),
      child: _SearchSheet(
        businessGate: businessGate,
        conditionMotor: conditionMotor,
        onResults: onResults,
      ),
    ),
  );
}

class _SearchSheet extends StatefulWidget {
  final String businessGate;
  final String conditionMotor;
  final void Function(List<Post> results) onResults;

  const _SearchSheet({
    required this.businessGate,
    required this.conditionMotor,
    required this.onResults,
  });

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  final TextEditingController _searchCtrl = TextEditingController();

  late final CarMakeService _carMakeService;
  late final CarModelService _carModelService;
  late final CarTrimService _carTrimService;

  List<CarMake> _carMakesRaw = [];
  List<dynamic> _carModelsRaw = [];
  List<String> _carMakeNames = [];
  List<String> _carModelNames = [];
  List<String> _carTrimNames = [];
  bool _loadingMakes = false;
  bool _loadingModels = false;
  bool _loadingTrims = false;

  String? _selectedMake;
  String? _selectedModel;
  String? _selectedTrim;
  String? _selectedYear;

  List<String> get _yearList {
    final current = DateTime.now().year;
    return List.generate(current - 1980 + 1, (i) => (current - i).toString());
  }

  @override
  void initState() {
    super.initState();
    _carMakeService = CarMakeService(Dio());
    _carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());
    _loadCarMakes();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCarMakes() async {
    setState(() => _loadingMakes = true);
    try {
      final makes = await _carMakeService.getCarMakes();
      if (!mounted) return;
      setState(() {
        _carMakesRaw = makes;
        _carMakeNames = makes
            .map((m) => m.name ?? '')
            .where((n) => n.isNotEmpty)
            .toList();
        _loadingMakes = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMakes = false);
    }
  }

  Future<void> _loadCarModels(String makeName) async {
    setState(() {
      _loadingModels = true;
      _carModelNames = [];
      _carTrimNames = [];
      _selectedModel = null;
      _selectedTrim = null;
    });
    try {
      final make = _carMakesRaw.firstWhereOrNull((m) => m.name == makeName);
      if (make?.id != null) {
        final models = await _carModelService.getCarModelsByMakeId(make!.id!);
        if (!mounted) return;
        setState(() {
          _carModelsRaw = models;
          _carModelNames = models
              .map((m) => m.name ?? '')
              .where((n) => n.isNotEmpty)
              .toList();
          _loadingModels = false;
        });
      } else {
        if (mounted) setState(() => _loadingModels = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  Future<void> _loadCarTrims(String modelName) async {
    setState(() {
      _loadingTrims = true;
      _carTrimNames = [];
      _selectedTrim = null;
    });
    try {
      final model = _carModelsRaw.firstWhereOrNull((m) => m.name == modelName);
      if (model?.id != null) {
        final trims = await _carTrimService.getCarTrims(model!.id!);
        if (!mounted) return;
        setState(() {
          _carTrimNames = trims
              .map((t) => t.name ?? '')
              .where((n) => n.isNotEmpty)
              .toList();
          _loadingTrims = false;
        });
      } else {
        if (mounted) setState(() => _loadingTrims = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingTrims = false);
    }
  }

  // void _doSearch() {
  //   final key = _searchCtrl.text.trim();
  //   if (key.isEmpty) {
  //     Constants.showToast(msg: S.of(context).searchKeyRequired);
  //     return;
  //   }
  //   context.read<SearchCubit>().search(
  //     searchKey: key,
  //     businessGate: widget.businessGate,
  //     conditionMotor: widget.conditionMotor,
  //     carMake: _selectedMake,
  //     carModel: _selectedModel,
  //     carTrim: _selectedTrim,
  //     modelYear: _selectedYear != null ? double.tryParse(_selectedYear!) : null,
  //   );
  // }
  void _doSearch() {
    final key = _searchCtrl.text.trim();
    context.read<SearchCubit>().search(
      searchKey: key.isEmpty ? null : key,
      businessGate: widget.businessGate,
      conditionMotor: widget.conditionMotor,
      carMake: _selectedMake,
      carModel: _selectedModel,
      carTrim: _selectedTrim,
      modelYear: _selectedYear != null ? double.tryParse(_selectedYear!) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;
    return BlocConsumer<SearchCubit, SearchState>(
      listener: (context, state) {
        if (state is SearchError) {
          Constants.showToast(msg: state.message);
        }
      },
      builder: (context, state) {
        final content = SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.w,
            16.h,
            16.w,
            24.h + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title ───────────────────────────────────────
              Center(
                child: Text(
                  S.of(context).searchCars,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Jannah',
                  ),
                ),
              ),
              SizedBox(height: 6.h),

              // ── Active context badge ─────────────────────────
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD2B095).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: Color(0xFFB49076),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '${widget.businessGate}  ·  ${widget.conditionMotor}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFFB49076),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // ── Search keyword (required) ────────────────────
              // _label(S.of(context).searchKey),
              _label('${S.of(context).searchKey} (${S.of(context).optional})'),
              SizedBox(height: 6.h),
              TextField(
                controller: _searchCtrl,
                style: TextStyle(fontSize: 13.sp),
                onSubmitted: (_) => _doSearch(),
                decoration: _inputDecoration(
                  hint: S.of(context).searchHint,
                  suffix: IconButton(
                    onPressed: _doSearch,
                    icon: Icon(
                      Icons.search_rounded,
                      color: const Color(0xFFB49076),
                      size: 20.sp,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              ),
              SizedBox(height: 14.h),

              // ── Car Make ─────────────────────────────────────
              _label('${S.of(context).carMake} (${S.of(context).optional})'),
              SizedBox(height: 6.h),
              _DropdownTile(
                hint: S.of(context).selectCarMake,
                value: _selectedMake,
                isLoading: _loadingMakes,
                onTap: () => _showCarMakeSheet(),
              ),
              SizedBox(height: 10.h),

              // ── Car Model ────────────────────────────────────
              _label('${S.of(context).carModel} (${S.of(context).optional})'),
              SizedBox(height: 6.h),
              _DropdownTile(
                hint: S.of(context).selectCarModel,
                value: _selectedModel,
                isLoading: _loadingModels,
                enabled: _selectedMake != null,
                onTap: () => _showSimpleSheet(
                  title: S.of(context).carModel,
                  options: _carModelNames,
                  selected: _selectedModel,
                  onSelect: (v) {
                    setState(() => _selectedModel = v);
                    _loadCarTrims(v);
                  },
                  onClear: () => setState(() {
                    _selectedModel = null;
                    _selectedTrim = null;
                    _carTrimNames = [];
                  }),
                ),
              ),
              SizedBox(height: 10.h),

              // ── Car Trim ─────────────────────────────────────
              _label('${S.of(context).carTrim} (${S.of(context).optional})'),
              SizedBox(height: 6.h),
              _DropdownTile(
                hint: S.of(context).selectCarTrim,
                value: _selectedTrim,
                isLoading: _loadingTrims,
                enabled: _selectedModel != null,
                onTap: () => _showSimpleSheet(
                  title: S.of(context).carTrim,
                  options: _carTrimNames,
                  selected: _selectedTrim,
                  onSelect: (v) => setState(() => _selectedTrim = v),
                  onClear: () => setState(() => _selectedTrim = null),
                ),
              ),
              SizedBox(height: 10.h),

              // ── Model Year ───────────────────────────────────
              _label('${S.of(context).modelYear} (${S.of(context).optional})'),
              SizedBox(height: 6.h),
              _DropdownTile(
                hint: S.of(context).selectModelYear,
                value: _selectedYear,
                onTap: () => _showSimpleSheet(
                  title: S.of(context).modelYear,
                  options: _yearList,
                  selected: _selectedYear,
                  onSelect: (v) => setState(() => _selectedYear = v),
                  onClear: () => setState(() => _selectedYear = null),
                ),
              ),
              SizedBox(height: 20.h),

              // ── Search button ────────────────────────────────
              if (state is SearchLoading)
                const Center(child: CircularProgressIndicator())
              else
                _GoldBtn(
                  label: S.of(context).search,
                  icon: Icons.search_rounded,
                  onTap: _doSearch,
                ),

              SizedBox(height: 20.h),

              // ── Results ──────────────────────────────────────
              if (state is SearchLoaded) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${S.of(context).results} (${state.results.length})',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    if (state.results.isNotEmpty)
                      InkWell(
                        onTap: () {
                          // Convert to Post list and apply filter
                          try {
                            final posts = state.results
                                .map(
                                  (r) =>
                                      Post.fromJson(r as Map<String, dynamic>),
                                )
                                .toList();
                            widget.onResults(posts);
                            Navigator.pop(context);
                          } catch (e) {
                            Constants.showToast(msg: 'Failed to apply results');
                          }
                        },
                        borderRadius: BorderRadius.circular(8.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            gradient: GradientsManager.mainGoldGradient(
                              context,
                            ),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            S.of(context).showResults,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 10.h),
                if (state.results.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      child: Text(
                        S.of(context).noResultsFound,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: ColorsManager.secondaryText(context),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                else
                  _ResultsList(results: state.results),
              ],
            ],
          ),
        );

        if (isTablet) {
          // 👇 على التابلت: يتحجم حسب المحتوى، بحد أقصى 85% من الشاشة للحماية
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: content,
          );
        }

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.5,
          maxChildSize: 0.96,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(
                16.w,
                16.h,
                16.w,
                24.h + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title ───────────────────────────────────────
                  Center(
                    child: Text(
                      S.of(context).searchCars,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Jannah',
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),

                  // ── Active context badge ─────────────────────────
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD2B095).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: const Color(0xFFD2B095).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: Color(0xFFB49076),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '${widget.businessGate}  ·  ${widget.conditionMotor}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFFB49076),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // ── Search keyword (required) ────────────────────
                  _label(S.of(context).searchKey),
                  SizedBox(height: 6.h),
                  TextField(
                    controller: _searchCtrl,
                    style: TextStyle(fontSize: 13.sp),
                    onSubmitted: (_) => _doSearch(),
                    decoration: _inputDecoration(
                      hint: S.of(context).searchHint,
                      suffix: IconButton(
                        onPressed: _doSearch,
                        icon: Icon(
                          Icons.search_rounded,
                          color: const Color(0xFFB49076),
                          size: 20.sp,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // ── Car Make ─────────────────────────────────────
                  _label(
                    '${S.of(context).carMake} (${S.of(context).optional})',
                  ),
                  SizedBox(height: 6.h),
                  _DropdownTile(
                    hint: S.of(context).selectCarMake,
                    value: _selectedMake,
                    isLoading: _loadingMakes,
                    onTap: () => _showCarMakeSheet(),
                  ),
                  SizedBox(height: 10.h),

                  // ── Car Model ────────────────────────────────────
                  _label(
                    '${S.of(context).carModel} (${S.of(context).optional})',
                  ),
                  SizedBox(height: 6.h),
                  _DropdownTile(
                    hint: S.of(context).selectCarModel,
                    value: _selectedModel,
                    isLoading: _loadingModels,
                    enabled: _selectedMake != null,
                    onTap: () => _showSimpleSheet(
                      title: S.of(context).carModel,
                      options: _carModelNames,
                      selected: _selectedModel,
                      onSelect: (v) {
                        setState(() => _selectedModel = v);
                        _loadCarTrims(v);
                      },
                      onClear: () => setState(() {
                        _selectedModel = null;
                        _selectedTrim = null;
                        _carTrimNames = [];
                      }),
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // ── Car Trim ─────────────────────────────────────
                  _label(
                    '${S.of(context).carTrim} (${S.of(context).optional})',
                  ),
                  SizedBox(height: 6.h),
                  _DropdownTile(
                    hint: S.of(context).selectCarTrim,
                    value: _selectedTrim,
                    isLoading: _loadingTrims,
                    enabled: _selectedModel != null,
                    onTap: () => _showSimpleSheet(
                      title: S.of(context).carTrim,
                      options: _carTrimNames,
                      selected: _selectedTrim,
                      onSelect: (v) => setState(() => _selectedTrim = v),
                      onClear: () => setState(() => _selectedTrim = null),
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // ── Model Year ───────────────────────────────────
                  _label(
                    '${S.of(context).modelYear} (${S.of(context).optional})',
                  ),
                  SizedBox(height: 6.h),
                  _DropdownTile(
                    hint: S.of(context).selectModelYear,
                    value: _selectedYear,
                    onTap: () => _showSimpleSheet(
                      title: S.of(context).modelYear,
                      options: _yearList,
                      selected: _selectedYear,
                      onSelect: (v) => setState(() => _selectedYear = v),
                      onClear: () => setState(() => _selectedYear = null),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // ── Search button ────────────────────────────────
                  if (state is SearchLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    _GoldBtn(
                      label: S.of(context).search,
                      icon: Icons.search_rounded,
                      onTap: _doSearch,
                    ),

                  SizedBox(height: 20.h),

                  // ── Results ──────────────────────────────────────
                  if (state is SearchLoaded) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${S.of(context).results} (${state.results.length})',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        if (state.results.isNotEmpty)
                          InkWell(
                            onTap: () {
                              // Convert to Post list and apply filter
                              try {
                                final posts = state.results
                                    .map(
                                      (r) => Post.fromJson(
                                        r as Map<String, dynamic>,
                                      ),
                                    )
                                    .toList();
                                widget.onResults(posts);
                                Navigator.pop(context);
                              } catch (e) {
                                Constants.showToast(
                                  msg: 'Failed to apply results',
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(8.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                gradient: GradientsManager.mainGoldGradient(
                                  context,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                S.of(context).showResults,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    if (state.results.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Text(
                            S.of(context).noResultsFound,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: ColorsManager.secondaryText(context),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      )
                    else
                      _ResultsList(results: state.results),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _label(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.bodyLarge?.color,
    ),
  );

  InputDecoration _inputDecoration({required String hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13.sp,
        color: ColorsManager.secondaryText(context),
        fontStyle: FontStyle.italic,
      ),
      filled: true,
      fillColor: Theme.of(context).scaffoldBackgroundColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: const Color(0xFFD2B095).withValues(alpha: 0.6),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: const Color(0xFFD2B095).withValues(alpha: 0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(color: Color(0xFFB49076), width: 1.5),
      ),
    );
  }

  void _showCarMakeSheet() {
    List<CarMake> filtered = [..._carMakesRaw];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setBS) {
            return FractionallySizedBox(
              heightFactor: 0.8,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: S.of(context).searchCarMake,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                      ),
                      onChanged: (q) => setBS(() {
                        filtered = _carMakesRaw
                            .where(
                              (m) => (m.name ?? '').toLowerCase().contains(
                                q.toLowerCase(),
                              ),
                            )
                            .toList();
                      }),
                    ),
                    SizedBox(height: 8.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedMake = null;
                            _selectedModel = null;
                            _selectedTrim = null;
                            _carModelNames = [];
                            _carTrimNames = [];
                          });
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          S.of(context).clear,
                          style: TextStyle(
                            color: ColorsManager.secondaryText(context),
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final make = filtered[i];
                          final isSel = _selectedMake == make.name;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedMake = make.name;
                                _selectedModel = null;
                                _selectedTrim = null;
                                _carModelNames = [];
                                _carTrimNames = [];
                              });
                              _loadCarModels(make.name ?? '');
                              Navigator.pop(ctx);
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 8.h,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 32,
                                    height: 32,
                                    child:
                                        make.image != null &&
                                            make.image!.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl:
                                                '${ApiConstants.imageApi}${make.image}',
                                            fit: BoxFit.contain,
                                            errorWidget: (_, __, ___) =>
                                                const Icon(
                                                  Icons.directions_car,
                                                  size: 20,
                                                ),
                                          )
                                        : const Icon(
                                            Icons.car_repair,
                                            size: 24,
                                          ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      make.name ?? '',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: isSel
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: isSel
                                            ? const Color(0xFFB49076)
                                            : Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                  ),
                                  if (isSel)
                                    const Icon(
                                      Icons.check_rounded,
                                      color: Color(0xFFB49076),
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    SizedBox(height: 8.h),
                    _GoldBtn(
                      label: S.of(context).confirm,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSimpleSheet({
    required String title,
    required List<String> options,
    required String? selected,
    required ValueChanged<String> onSelect,
    VoidCallback? onClear,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        List<String> filtered = [...options];
        return StatefulBuilder(
          builder: (ctx, setBS) {
            return FractionallySizedBox(
              heightFactor: 0.75,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    TextField(
                      decoration: InputDecoration(
                        hintText: '${S.of(context).search} $title',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                      ),
                      onChanged: (q) => setBS(() {
                        filtered = options
                            .where(
                              (o) => o.toLowerCase().contains(q.toLowerCase()),
                            )
                            .toList();
                      }),
                    ),
                    SizedBox(height: 8.h),
                    if (onClear != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            onClear();
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            S.of(context).clear,
                            style: TextStyle(
                              color: ColorsManager.secondaryText(context),
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    SizedBox(height: 4.h),
                    const Divider(height: 1),
                    Expanded(
                      child: options.isEmpty
                          ? Center(
                              child: Text(
                                S.of(context).noResultsFound,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: ColorsManager.secondaryText(context),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (_, i) {
                                final item = filtered[i];
                                final isSel = selected == item;
                                return InkWell(
                                  onTap: () {
                                    onSelect(item);
                                    Navigator.pop(ctx);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 10.h,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: isSel
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                              color: isSel
                                                  ? const Color(0xFFB49076)
                                                  : Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.color,
                                            ),
                                          ),
                                        ),
                                        if (isSel)
                                          const Icon(
                                            Icons.check_rounded,
                                            color: Color(0xFFB49076),
                                            size: 18,
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(height: 1),
                    SizedBox(height: 8.h),
                    _GoldBtn(
                      label: S.of(context).confirm,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Results list ───────────────────────────────────────────────────────────────
class _ResultsList extends StatelessWidget {
  final List<dynamic> results;
  const _ResultsList({required this.results});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: results.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: const Color(0xFFD2B095).withValues(alpha: 0.3),
      ),
      itemBuilder: (context, index) {
        final item = results[index] as Map<String, dynamic>;
        final post = item['post'] as Map<String, dynamic>? ?? {};
        final user = item['user'] as Map<String, dynamic>? ?? {};
        final logo = item['imageCarMake'];

        final make = post['carMake'] ?? '';
        final model = post['carModel'] ?? '';
        final trim = post['carTrim'] ?? '';
        final year = post['modelYear']?.toString() ?? '';
        final userName = '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'
            .trim();
        final city = user['city'] ?? '';
        final usedAndNew = post['usedAndNew'] as Map<String, dynamic>? ?? {};
        final price = usedAndNew['sellingPriceNumber'];
        final priceText = (price != null && price > 0)
            ? 'AED $price'
            : S.of(context).priceOnRequest;

        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          leading: logo != null
              ? CachedNetworkImage(
                  imageUrl: '${ApiConstants.imageApi}$logo',
                  width: 40.w,
                  height: 40.h,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => const Icon(Icons.directions_car),
                )
              : const Icon(Icons.directions_car),
          title: Text(
            '$make $model $trim $year',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '$userName · $city · $priceText',
            style: TextStyle(
              fontSize: 11.sp,
              color: ColorsManager.secondaryText(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}

// ── Shared widgets ─────────────────────────────────────────────────────────────
class _DropdownTile extends StatelessWidget {
  final String hint;
  final String? value;
  final bool isLoading;
  final bool enabled;
  final VoidCallback? onTap;

  const _DropdownTile({
    required this.hint,
    required this.value,
    this.isLoading = false,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled && !isLoading ? onTap : null,
      child: InputDecorator(
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: enabled
                  ? const Color(0xFFD2B095).withValues(alpha: 0.6)
                  : Colors.grey.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: const Color(0xFFD2B095).withValues(alpha: 0.6),
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          fillColor: Theme.of(context).scaffoldBackgroundColor,
          filled: true,
        ),
        child: Row(
          children: [
            Expanded(
              child: isLoading
                  ? Text(
                      'Loading...',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: ColorsManager.secondaryText(context),
                      ),
                    )
                  : Text(
                      value ?? hint,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: value == null
                            ? ColorsManager.secondaryText(context)
                            : Theme.of(context).textTheme.bodyLarge?.color,
                        fontStyle: value == null
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            if (isLoading)
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: const Color(0xFFB49076),
                ),
              )
            else
              Icon(
                Icons.arrow_drop_down,
                color: enabled
                    ? const Color(0xFFB49076)
                    : Colors.grey.withValues(alpha: 0.4),
              ),
          ],
        ),
      ),
    );
  }
}

class _GoldBtn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _GoldBtn({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 13.h),
        decoration: BoxDecoration(
          gradient: GradientsManager.mainGoldGradient(context),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA67F62).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.black, size: 18.sp),
              SizedBox(width: 8.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black,
                fontFamily: 'Jannah',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
