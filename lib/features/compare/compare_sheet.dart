import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/gradientscolor.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/features/carMake/carMake_model.dart';
import 'package:damarota_new/features/carMake/carMake_service.dart';
import 'package:damarota_new/features/carModel/carModel_service.dart';
import 'package:damarota_new/features/carTrim/carTrim_service.dart';
import 'package:damarota_new/features/compare/compare_cubit.dart';
import 'package:damarota_new/features/compare/compare_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:damarota_new/generated/l10n.dart';

// ── Public entry point ─────────────────────────────────────────────────────────
void showCompareSheet(BuildContext context, String businessGate) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => CompareCubit(),
      child: _CompareSheet(initialBusinessGate: businessGate),
    ),
  );
}

// ── Floating Compare Button widget ─────────────────────────────────────────────
// Use this widget inside a Stack positioned at bottom-right
class CompareFloatingButton extends StatelessWidget {
  final String businessGate;

  const CompareFloatingButton({super.key, required this.businessGate});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showCompareSheet(context, businessGate),
      borderRadius: BorderRadius.circular(28.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: GradientsManager.mainGoldGradient(context),
          borderRadius: BorderRadius.circular(28.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA67F62).withOpacity(0.45),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon(
            //   Icons.compare_arrows_rounded,
            //   color: Colors.black,
            //   size: 18.sp,
            // ),
            Image.asset(
              'assets/images/compare.png',
              height: 18.h,
              width: 18.w,
              color: Colors.black,
            ),

            SizedBox(width: 6.w),
            Text(
              S.of(context).compare,
              style: TextStyle(
                fontSize: 13.sp,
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

// ── Main sheet widget ──────────────────────────────────────────────────────────
class _CompareSheet extends StatefulWidget {
  final String initialBusinessGate;
  const _CompareSheet({required this.initialBusinessGate});

  @override
  State<_CompareSheet> createState() => _CompareSheetState();
}

class _CompareSheetState extends State<_CompareSheet> {
  int _activeSlot = 1;

  late String _businessGate;
  String _conditionMotor = 'New';

  final TextEditingController _searchController = TextEditingController();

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

  // Keep last search results so they persist after slot selection
  List<dynamic> _lastResults = [];

  static const List<String> _businessGates = ['Sell', 'Auction'];
  static const List<String> _conditions = ['New', 'Damage', 'Used'];

  bool get _isRental => _businessGate == 'Rental';

  List<String> get _yearList {
    final current = DateTime.now().year;
    return List.generate(current - 1980 + 1, (i) => (current - i).toString());
  }

  @override
  void initState() {
    super.initState();
    _businessGate = widget.initialBusinessGate;
    _carMakeService = CarMakeService(Dio());
    _carModelService = CarModelService();
    _carTrimService = CarTrimService(Dio());
    _loadCarMakes();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
  //   final key = _searchController.text.trim();
  //   if (key.isEmpty) {
  //     Constants.showToast(msg: S.of(context).searchKeyRequired);
  //     return;
  //   }
  //   context.read<CompareCubit>().searchCars(
  //     businessGate: _isRental ? 'Sell' : _businessGate,
  //     conditionMotor: _conditionMotor,
  //     searchKey: key,
  //     carMake: _selectedMake,
  //     carModel: _selectedModel,
  //     carTrim: _selectedTrim,
  //     modelYear: _selectedYear != null ? double.tryParse(_selectedYear!) : null,
  //     isRent: _isRental,
  //   );
  // }
  void _doSearch() {
    final key = _searchController.text.trim();
    context.read<CompareCubit>().searchCars(
      businessGate: _isRental ? 'Sell' : _businessGate,
      conditionMotor: _conditionMotor,
      searchKey: key.isEmpty ? null : key,
      carMake: _selectedMake,
      carModel: _selectedModel,
      carTrim: _selectedTrim,
      modelYear: _selectedYear != null ? double.tryParse(_selectedYear!) : null,
      isRent: _isRental,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CompareCubit, CompareState>(
      listener: (context, state) {
        if (state is CompareError) {
          Constants.showToast(msg: state.message);
        }
        if (state is CompareSearchLoaded) {
          setState(() => _lastResults = state.results);
        }
      },
      builder: (context, state) {
        final cubit = context.read<CompareCubit>();

        if (state is CompareLoaded) {
          return _CompareResultView(
            car1: state.car1,
            car2: state.car2,
            onReset: () => cubit.clearSelection(),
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
              // padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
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
                      S.of(context).compareCars,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Jannah',
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // ── Two car slots ────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _CarSlot(
                          label: S.of(context).car1,
                          car: cubit.selectedCar1,
                          isActive: _activeSlot == 1,
                          onTap: () => setState(() => _activeSlot = 1),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _CarSlot(
                          label: S.of(context).car2,
                          car: cubit.selectedCar2,
                          isActive: _activeSlot == 2,
                          onTap: () => setState(() => _activeSlot = 2),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  Text(
                    _activeSlot == 1
                        ? S.of(context).selectingCar1
                        : S.of(context).selectingCar2,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFFB49076),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // ── Business Gate chips (hidden for Rental) ──────
                  if (!_isRental) ...[
                    _sectionLabel(S.of(context).businessGate),
                    SizedBox(height: 6.h),
                    _ChipSelector(
                      options: _businessGates,
                      selected: _businessGate,
                      onSelect: (v) => setState(() => _businessGate = v),
                    ),
                    SizedBox(height: 12.h),
                  ],

                  // ── Condition Motor chips ────────────────────────
                  _sectionLabel(S.of(context).conditionMotor),
                  SizedBox(height: 6.h),
                  _ChipSelector(
                    options: _conditions,
                    selected: _conditionMotor,
                    onSelect: (v) => setState(() => _conditionMotor = v),
                  ),
                  SizedBox(height: 16.h),

                  // ── Car Make ─────────────────────────────────────
                  _sectionLabel(S.of(context).carMake),
                  SizedBox(height: 6.h),
                  _buildDropdownField(
                    hint: S.of(context).selectCarMake,
                    value: _selectedMake,
                    isLoading: _loadingMakes,
                    onTap: () => _showCarMakeSheet(),
                  ),
                  SizedBox(height: 12.h),

                  // ── Car Model ────────────────────────────────────
                  _sectionLabel(S.of(context).carModel),
                  SizedBox(height: 6.h),
                  _buildDropdownField(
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
                  SizedBox(height: 12.h),

                  // ── Car Trim ─────────────────────────────────────
                  _sectionLabel(S.of(context).carTrim),
                  SizedBox(height: 6.h),
                  _buildDropdownField(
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
                  SizedBox(height: 12.h),

                  // ── Model Year ───────────────────────────────────
                  _sectionLabel(S.of(context).modelYear),
                  SizedBox(height: 6.h),
                  _buildDropdownField(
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
                  SizedBox(height: 12.h),

                  // ── Search keyword ───────────────────────────────
                  // _sectionLabel(S.of(context).searchKey),
                  _sectionLabel(
                    '${S.of(context).searchKey} (${S.of(context).optional})',
                  ),
                  SizedBox(height: 6.h),
                  _buildTextField(
                    controller: _searchController,
                    hint: S.of(context).searchHint,
                  ),
                  SizedBox(height: 20.h),

                  // ── Search button ────────────────────────────────
                  if (state is CompareSearchLoading)
                    const Center(child: CircularProgressIndicator())
                  else
                    _GoldButton(
                      label: S.of(context).search,
                      icon: Icons.search_rounded,
                      onTap: _doSearch,
                    ),

                  SizedBox(height: 16.h),

                  // ── Results ──────────────────────────────────────
                  if (_lastResults.isNotEmpty)
                    _SearchResultsList(
                      results: _lastResults,
                      onSelect: (car) {
                        cubit.selectCar(car, _activeSlot);
                        if (_activeSlot == 1) {
                          setState(() => _activeSlot = 2);
                        }
                      },
                    ),

                  SizedBox(height: 20.h),

                  // ── Compare button (both slots filled) ───────────
                  if (cubit.selectedCar1 != null &&
                      cubit.selectedCar2 != null) ...[
                    if (state is CompareLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      _GoldButton(
                        label: S.of(context).compareNow,
                        icon: Icons.compare_arrows_rounded,
                        onTap: () => cubit.compare(),
                      ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── helpers ────────────────────────────────────────────────────
  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    );
  }

  Widget _buildDropdownField({
    required String hint,
    required String? value,
    bool isLoading = false,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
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
                  ? const Color(0xFFD2B095).withOpacity(0.6)
                  : Colors.grey.withOpacity(0.3),
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: const Color(0xFFD2B095).withOpacity(0.6),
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
                    : Colors.grey.withOpacity(0.4),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(fontSize: 13.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 13.sp,
          color: ColorsManager.secondaryText(context),
          fontStyle: FontStyle.italic,
        ),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: const Color(0xFFD2B095).withOpacity(0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(
            color: const Color(0xFFD2B095).withOpacity(0.6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFB49076), width: 1.5),
        ),
        suffixIcon: Icon(
          Icons.search,
          color: const Color(0xFFB49076),
          size: 20.sp,
        ),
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
                          final isSelected = _selectedMake == make.name;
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
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? const Color(0xFFB49076)
                                            : Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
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
                    _GoldButton(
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
                                final isSelected = selected == item;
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
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w400,
                                              color: isSelected
                                                  ? const Color(0xFFB49076)
                                                  : Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.color,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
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
                    _GoldButton(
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

// ── Chip selector ──────────────────────────────────────────────────────────────
class _ChipSelector extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _ChipSelector({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      children: options.map((opt) {
        final isSelected = opt == selected;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? GradientsManager.mainGoldGradient(context)
                  : null,
              color: isSelected
                  ? null
                  : Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : const Color(0xFFD2B095).withOpacity(0.5),
              ),
            ),
            child: Text(
              opt,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? Colors.black
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Gold button ────────────────────────────────────────────────────────────────
class _GoldButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _GoldButton({required this.label, required this.onTap, this.icon});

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
              color: const Color(0xFFA67F62).withOpacity(0.3),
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

// ── Car slot ───────────────────────────────────────────────────────────────────
class _CarSlot extends StatelessWidget {
  final String label;
  final Map<String, dynamic>? car;
  final bool isActive;
  final VoidCallback onTap;

  const _CarSlot({
    required this.label,
    required this.car,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = car == null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isActive
                ? const Color(0xFFB49076)
                : const Color(0xFFD2B095).withOpacity(0.4),
            width: isActive ? 1.8 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: const Color(0xFFB49076),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
            if (isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Icon(
                    Icons.add_circle_outline,
                    color: const Color(0xFFD2B095).withOpacity(0.7),
                    size: 28.sp,
                  ),
                ),
              )
            else ...[
              if (car!['imageCarMake'] != null)
                CachedNetworkImage(
                  imageUrl: '${ApiConstants.imageApi}${car!['imageCarMake']}',
                  height: 28.h,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              SizedBox(height: 4.h),
              Text(
                '${car!['post']['carMake'] ?? ''} ${car!['post']['carModel'] ?? ''}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${car!['post']['carTrim'] ?? ''} ${car!['post']['modelYear'] ?? ''}',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: ColorsManager.secondaryText(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Search results list ────────────────────────────────────────────────────────
class _SearchResultsList extends StatelessWidget {
  final List<dynamic> results;
  final Function(Map<String, dynamic>) onSelect;

  const _SearchResultsList({required this.results, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Center(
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
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: results.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: const Color(0xFFD2B095).withOpacity(0.3)),
      itemBuilder: (context, index) {
        final item = results[index] as Map<String, dynamic>;
        final post = item['post'] as Map<String, dynamic>? ?? {};
        final user = item['user'] as Map<String, dynamic>? ?? {};
        final make = post['carMake'] ?? '';
        final model = post['carModel'] ?? '';
        final trim = post['carTrim'] ?? '';
        final year = post['modelYear']?.toString() ?? '';
        final logo = item['imageCarMake'];
        final userName = '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'
            .trim();
        final city = user['city'] ?? '';

        final usedAndNew = post['usedAndNew'] as Map<String, dynamic>? ?? {};
        final price = usedAndNew['sellingPriceNumber'];
        final priceAsking = usedAndNew['sellingPriceasking'] ?? '';
        final priceText = (price != null && price > 0)
            ? 'AED ${price.toString()}'
            : priceAsking == 'Asking'
            ? S.of(context).priceOnRequest
            : priceAsking;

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
          trailing: InkWell(
            onTap: () => onSelect(item),
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: GradientsManager.mainGoldGradient(context),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                S.of(context).select,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Compare result view ────────────────────────────────────────────────────────
class _CompareResultView extends StatelessWidget {
  final Map<String, dynamic> car1;
  final Map<String, dynamic> car2;
  final VoidCallback onReset;

  const _CompareResultView({
    required this.car1,
    required this.car2,
    required this.onReset,
  });

  // Parse priceEvaluation from car map
  Map<String, dynamic>? _eval(Map<String, dynamic> car) {
    final e = car['priceEvaluation'];
    if (e is Map<String, dynamic>) return e;
    return null;
  }

  // Format price with currency
  String _formatPrice(dynamic price, {String suffix = ''}) {
    if (price == null) return '—';
    final n = price is num ? price.toInt() : int.tryParse(price.toString());
    if (n == null || n == 0) return S_placeholder;
    return 'AED ${_fmt(n)}$suffix';
  }

  static const S_placeholder = '—';

  String _fmt(int n) {
    // Simple thousands separator
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final eval1 = _eval(car1);
    final eval2 = _eval(car2);

    final specs = [
      _SpecRow(S.of(context).specMake, car1['make'], car2['make']),
      _SpecRow(S.of(context).specModel, car1['model'], car2['model']),
      _SpecRow(S.of(context).specTrim, car1['trim'], car2['trim']),
      _SpecRow(
        S.of(context).specYear,
        car1['year']?.toString(),
        car2['year']?.toString(),
      ),
      _SpecRow(
        S.of(context).specPrice,
        _formatPrice(car1['price']),
        _formatPrice(car2['price']),
      ),
      _SpecRow(
        S.of(context).monthlyPrice,
        _formatPrice(car1['monthlyPrice'], suffix: '/mo'),
        _formatPrice(car2['monthlyPrice'], suffix: '/mo'),
      ),
      _SpecRow(S.of(context).fuel, car1['fuel'], car2['fuel']),
      _SpecRow(
        S.of(context).transmission,
        car1['transmission'],
        car2['transmission'],
      ),
      _SpecRow(
        S.of(context).driveSystem,
        car1['driveSystem'],
        car2['driveSystem'],
      ),
      _SpecRow(
        S.of(context).engineCapacity,
        car1['engineCapacity'],
        car2['engineCapacity'],
      ),
      _SpecRow(S.of(context).cylinder, car1['cylinders'], car2['cylinders']),
      _SpecRow(S.of(context).mileage, car1['mileageKm'], car2['mileageKm']),
      _SpecRow(S.of(context).extColor, car1['extColor'], car2['extColor']),
      _SpecRow(S.of(context).intColor, car1['intColor'], car2['intColor']),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            children: [
              Text(
                S.of(context).comparisonResult,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Jannah',
                ),
              ),
              SizedBox(height: 16.h),

              // ── Car header row ──────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 90.w),
                  Expanded(child: _carHeader(context, car1)),
                  SizedBox(width: 8.w),
                  Expanded(child: _carHeader(context, car2)),
                ],
              ),
              SizedBox(height: 16.h),

              // ── Price Evaluation cards ──────────────────────
              if (eval1 != null || eval2 != null) ...[
                _sectionDivider(context, S.of(context).priceEvaluation),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: eval1 != null
                          ? _PriceEvalCard(eval: eval1)
                          : const SizedBox.shrink(),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: eval2 != null
                          ? _PriceEvalCard(eval: eval2)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
              ],

              // ── Spec divider ────────────────────────────────
              _sectionDivider(context, S.of(context).specifications),
              SizedBox(height: 8.h),

              // ── Spec rows ───────────────────────────────────
              ...specs.asMap().entries.map((entry) {
                final isAlt = entry.key.isOdd;
                final spec = entry.value;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isAlt
                        ? (isDark
                              ? Colors.white.withOpacity(0.05)
                              : const Color(0xFFD2B095).withOpacity(0.08))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90.w,
                        child: Text(
                          spec.label,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: ColorsManager.secondaryText(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          spec.val1 ?? '—',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          spec.val2 ?? '—',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              SizedBox(height: 24.h),

              _GoldButton(
                label: S.of(context).compareAgain,
                icon: Icons.refresh_rounded,
                onTap: onReset,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionDivider(BuildContext context, String label) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16.h,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD2B095), Color(0xFFA67F62)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontFamily: 'Jannah',
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            height: 1,
            color: const Color(0xFFD2B095).withOpacity(0.3),
          ),
        ),
      ],
    );
  }

  Widget _carHeader(BuildContext context, Map<String, dynamic> car) {
    final user = car['user'] as Map<String, dynamic>? ?? {};
    final logo = user['logo'];
    return Column(
      children: [
        if (logo != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: CachedNetworkImage(
              imageUrl: '${ApiConstants.imageApi}$logo',
              height: 38.h,
              width: 38.w,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) =>
                  const Icon(Icons.store_outlined, size: 24),
            ),
          ),
        SizedBox(height: 4.h),
        if (car['imageCarMake'] != null)
          CachedNetworkImage(
            imageUrl: '${ApiConstants.imageApi}${car['imageCarMake']}',
            height: 24.h,
            fit: BoxFit.contain,
            errorWidget: (_, __, ___) => const SizedBox.shrink(),
          ),
        SizedBox(height: 4.h),
        Text(
          '${car['make'] ?? ''} ${car['model'] ?? ''}',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
        ),
        Text(
          user['name'] ?? '',
          style: TextStyle(fontSize: 10.sp, color: const Color(0xFFB49076)),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Price evaluation card ──────────────────────────────────────────────────────
class _PriceEvalCard extends StatelessWidget {
  final Map<String, dynamic> eval;

  const _PriceEvalCard({required this.eval});

  @override
  Widget build(BuildContext context) {
    final evaluation = eval['evaluation'] as String? ?? '';
    final colorCode = eval['colorCode'] as String? ?? '#6c757d';
    final deviation = (eval['deviationPercentage'] as num?)?.toDouble() ?? 0.0;

    // Parse hex color
    Color evalColor;
    try {
      final hex = colorCode.replaceAll('#', '');
      evalColor = Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      evalColor = Colors.grey;
    }

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: evalColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: evalColor.withOpacity(0.4), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Color-coded dot indicator
          Container(
            width: 10.w,
            height: 10.h,
            decoration: BoxDecoration(color: evalColor, shape: BoxShape.circle),
          ),
          SizedBox(height: 6.h),
          // Evaluation text
          Text(
            evaluation,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: evalColor,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          // Deviation percentage (only when non-zero)
          if (deviation > 0) ...[
            SizedBox(height: 6.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: evalColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                '${deviation.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: evalColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SpecRow {
  final String label;
  final String? val1;
  final String? val2;
  _SpecRow(this.label, this.val1, this.val2);
}
