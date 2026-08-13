import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/post_image_saver.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:damarota_new/features/post/widgets/alerts/refresh_alert.dart';
import 'package:damarota_new/features/post/widgets/alerts/returnfromsold_alert.dart';
import 'package:damarota_new/features/post/widgets/alerts/sold_alert.dart';
import 'package:damarota_new/features/post/widgets/alerts/today_alert.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/utils.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../../core/theming/colors.dart';
import '../../../../core/theming/gradientscolor.dart';
import '../../../../core/theming/styles.dart';
import '../../../../generated/l10n.dart';
import '../../../alert_search/alert_search_cubit.dart';
import '../../../carMake/carMake_model.dart';
import '../../../carMake/carMake_service.dart';
import '../../../carModel/carModel_service.dart';
import '../../../carTrim/carTrim_service.dart';
import '../../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../../../home/widgets/buildCopyLinkContent.dart';
import '../../../home/widgets/report_list_widget.dart';
import 'edit_alert.dart';
import 'feature_alert.dart';
import 'package:intl/intl.dart';

String _selectedTitle = 'Report List';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }
    final formatted = NumberFormat.decimalPattern(
      'en_US',
    ).format(int.parse(digitsOnly));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

void showCreateAlertSheet({
  required BuildContext context,
  required Post postModel,
}) {
  if (uId == null) {
    showNeedLoginSheet(context);
    return;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    constraints: BoxConstraints(
      minHeight: 420.h, // same as before
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    builder: (sheetContext) {
      final keyboardHeight = MediaQuery.of(sheetContext).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.only(
          bottom: keyboardHeight,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: _InlineAlertForm(post: postModel.post?.toJson()),
        ),
      );
    },
  );
}

void showPostOptionsSheet({
  required BuildContext context,
  required int postId,
}) {
  if (uId == null) {
    showNeedLoginSheet(context);
    return;
  }

  _selectedTitle = 'Report List';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    constraints: BoxConstraints(
      minHeight: 420.h, // ← back to original
      maxHeight: MediaQuery.of(context).size.height * 0.85,
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setState) {
          final keyboardHeight = MediaQuery.of(sheetContext).viewInsets.bottom;

          return Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTitleButton(sheetContext, 'Report List', setState),
                      _buildTitleButton(sheetContext, 'Copy Link', setState),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    height: (350.h - keyboardHeight).clamp(
                      120.h,
                      350.h,
                    ), // ← back to original
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: _selectedTitle == 'Report List'
                          ? ReportListWidget(postId: postId)
                          : CopyLinkWidget(postId: postId),
                    ),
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

// ─── parentAlert: used on Profile page ───────────────────────────────────────
Widget parentAlert({
  required BuildContext context,
  required int postId,
  required bool isFeatured,
  required Post postModel,
  bool isProfile = false,
  bool issold = false,
  GlobalKey? repaintKey,
}) {
  return InkWell(
    onTap: () {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        isScrollControlled: true,
        builder: (sheetContext) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              top: 16,
              left: 16,
              right: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isProfile) ToDayAlert(sheetContext, postId),
                if (isProfile && issold) returnFromSoldAlert(postId),
                if (isProfile && !issold) ...[
                  EditDialog(sheetContext, postId, postModel),
                  RefreshAlert(context: sheetContext, postId: postId),
                  FeatureAlert(
                    postId: postId,
                    context: sheetContext,
                    isFeatured: isFeatured,
                  ),
                  SoldAlert(sheetContext, postId),
                  // ── Save as Image (profile) ──────────────────────────
                  if (repaintKey != null)
                    ListTile(
                      leading: Icon(
                        Icons.download_rounded,
                        color: ColorsManager.deepGold(sheetContext),
                      ),
                      title: const Text('Save as Image'),
                      onTap: () async {
                        // Capture BEFORE closing the sheet
                        await PostImageSaver.captureAndSave(
                          context, // outer screen context for SnackBar
                          repaintKey,
                          'post_$postId',
                        );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    ),
                ],
                SizedBox(height: 16.h),
              ],
            ),
          );
        },
      );
    },
    child: ClipRRect(
      borderRadius: BorderRadius.circular(
        4.0,
      ), // الكيرف ده هيقص الزوايا الرمادي اللي طالعة برة شكل الشارع
      child: Container(
        width: 24.0,
        height: 24.0,
        color: Colors.grey.withValues(
          alpha: 0.25,
        ), // اللون الرمادي (أرضية الشارع) جوة الكليب
        padding: const EdgeInsets.all(
          3.0,
        ), // مسافة صغيرة عشان الرمادي يبان من الحواف جوة
        child: Image.asset(
          'assets/images/3dots.png', // صورة الشارع
          fit: BoxFit.contain,
          color: Theme.of(context).primaryColor, // لون خطوط الشارع نفسه
        ),
      ),
    ),
  );
}

Widget parentAlertForPost({
  required BuildContext context,
  required int postId,
  required bool isFeatured,
  required Post postModel,
  GlobalKey? repaintKey,
}) {
  return InkWell(
    onTap: () => showPostOptionsSheet(context: context, postId: postId),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4.0),
      child: Container(
        width: 24.0,
        height: 24.0,
        color: Colors.grey.withValues(alpha: 0.25),
        padding: const EdgeInsets.all(3.0),
        child: Image.asset(
          'assets/images/3dots.png',
          width: 22.0,
          height: 22.0,
          fit: BoxFit.contain,
          color: Theme.of(context).primaryColor,
        ),
      ),
    ),
  );
}

// ─── Tab button ───────────────────────────────────────────────────────────────
Widget _buildTitleButton(
  BuildContext context,
  String title,
  StateSetter setState,
) {
  final bool isSelected = _selectedTitle == title;

  return Container(
    decoration: BoxDecoration(
      gradient: isSelected ? GradientsManager.mainGoldGradient(context) : null,
      color: isSelected ? null : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
    ),
    child: ElevatedButton(
      onPressed: () => setState(() => _selectedTitle = title),
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(Colors.transparent),
        elevation: WidgetStateProperty.all(0),
        shadowColor: WidgetStateProperty.all(Colors.transparent),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.white70
                    : Colors.black),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}

// ─── Dynamic content (Report / Copy Link / Alert) ────────────────────────────
Widget _buildDynamicContent(
  BuildContext context,
  StateSetter setState,
  int postId, {
  Post? postModel,
  GlobalKey? repaintKey,
  required BuildContext outerContext,
  required BuildContext sheetContext,
}) {
  if (_selectedTitle == 'Report List') {
    return ReportListWidget(postId: postId);
  } else if (_selectedTitle == 'Copy Link') {
    return CopyLinkWidget(postId: postId);
  } else if (_selectedTitle == 'Alert') {
    return _InlineAlertForm(post: postModel?.post?.toJson());
  } else if (_selectedTitle == 'Save as Image') {
    return _SaveAsImagePanel(
      outerContext: outerContext,
      sheetContext: sheetContext,
      repaintKey: repaintKey!,
      postId: postId,
    );
  }
  return const SizedBox.shrink();
}

// ─── Inline Alert Form ───────────────────────────────────────────────────────
class _InlineAlertForm extends StatefulWidget {
  final Map<String, dynamic>? post;
  const _InlineAlertForm({this.post});

  @override
  State<_InlineAlertForm> createState() => _InlineAlertFormState();
}

class _InlineAlertFormState extends State<_InlineAlertForm> {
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

  final TextEditingController _priceCtrl = TextEditingController();

  bool _loading = false;
  bool _done = false;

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
    // Do NOT pre-fill here — we pre-fill after API loads in _loadCarMakes
    _loadCarMakes();
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  // ─── Offer icon → Create Alert sheet ─────────────────────────────────────────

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

      // ── Pre-fill from post AFTER makes are loaded ──────────────
      final p = widget.post;
      if (p != null) {
        final postMake = p['carMake'] as String?;
        // Fix year format: API returns 2025.0, parse as num then toInt
        final rawYear = p['modelYear'];
        final parsedYear = rawYear != null
            ? (rawYear is num
                  ? rawYear.toInt().toString()
                  : rawYear.toString().split('.').first)
            : null;

        if (postMake != null && _carMakeNames.contains(postMake)) {
          setState(() {
            _selectedMake = postMake;
            _selectedYear = parsedYear;
          });
          await _loadCarModels(
            postMake,
            prefillModel: p['carModel'] as String?,
          );
        } else {
          if (parsedYear != null) {
            setState(() => _selectedYear = parsedYear);
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMakes = false);
    }
  }

  Future<void> _loadCarModels(String makeName, {String? prefillModel}) async {
    setState(() {
      _loadingModels = true;
      _carModelNames = [];
      _carTrimNames = [];
    });
    try {
      final make = _carMakesRaw.firstWhereOrNull((m) => m.name == makeName);
      if (make?.id != null) {
        final models = await _carModelService.getCarModelsByMakeId(make!.id!);
        if (!mounted) return;
        final names = models
            .map((m) => m.name ?? '')
            .where((n) => n.isNotEmpty)
            .toList();
        setState(() {
          _carModelsRaw = models;
          _carModelNames = names;
          _loadingModels = false;
          // Pre-fill model if provided and exists in list
          if (prefillModel != null && names.contains(prefillModel)) {
            _selectedModel = prefillModel;
          }
        });
        // If model was pre-filled, load its trims too
        if (_selectedModel != null) {
          await _loadCarTrims(
            _selectedModel!,
            prefillTrim: widget.post?['carTrim'] as String?,
          );
        }
      } else {
        if (mounted) setState(() => _loadingModels = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  Future<void> _loadCarTrims(String modelName, {String? prefillTrim}) async {
    setState(() {
      _loadingTrims = true;
      _carTrimNames = [];
    });
    try {
      final model = _carModelsRaw.firstWhereOrNull((m) => m.name == modelName);
      if (model?.id != null) {
        final trims = await _carTrimService.getCarTrims(model!.id!);
        if (!mounted) return;
        final names = trims
            .map((t) => t.name ?? '')
            .where((n) => n.isNotEmpty)
            .toList();
        setState(() {
          _carTrimNames = names;
          _loadingTrims = false;
          if (prefillTrim != null && names.contains(prefillTrim)) {
            _selectedTrim = prefillTrim;
          }
        });
      } else {
        if (mounted) setState(() => _loadingTrims = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingTrims = false);
    }
  }

  Future<void> _submit() async {
    final make = _selectedMake;
    final model = _selectedModel;
    // Year stored as clean int string e.g. "2025"
    final year = int.tryParse(_selectedYear?.split('.').first ?? '');
    final price =
        double.tryParse(_priceCtrl.text.replaceAll(',', '').trim()) ?? 0;
    if (make == null || make.isEmpty) {
      Constants.showToast(msg: S.of(context).selectCarMake);
      return;
    }
    if (model == null || model.isEmpty) {
      Constants.showToast(msg: S.of(context).selectCarModel);
      return;
    }
    if (year == null) {
      Constants.showToast(msg: S.of(context).selectModelYear);
      return;
    }
    if (price <= 0) {
      Constants.showToast(msg: S.of(context).enterMaxPrice);
      return;
    }

    setState(() => _loading = true);
    try {
      final cubit = AlertSearchCubit();
      await cubit.createAlert(
        carMake: make,
        carModel: model,
        modelYear: year,
        maxPrice: price,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _done = true;
      });
      Constants.showToast(msg: S.of(context).alertCreatedSuccessfully);
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        Constants.showToast(msg: S.of(context).failedToCreateAlert);
      }
    }
  }

  void _showCarMakeSheet() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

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
                      onChanged: (q) {
                        setBS(() {
                          filtered = _carMakesRaw
                              .where(
                                (m) => (m.name ?? '').toLowerCase().contains(
                                  q.toLowerCase(),
                                ),
                              )
                              .toList();
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    Align(
                      alignment: isArabic
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedMake = null;
                            _selectedModel = null;
                            _selectedTrim = null;
                            _carModelNames = [];
                            _carTrimNames = [];
                          });
                          setBS(() {});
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
                    _buildGoldButton(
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
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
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
                      onChanged: (q) {
                        setBS(() {
                          filtered = options
                              .where(
                                (o) =>
                                    o.toLowerCase().contains(q.toLowerCase()),
                              )
                              .toList();
                        });
                      },
                    ),
                    SizedBox(height: 8.h),
                    if (onClear != null)
                      Align(
                        alignment: isArabic
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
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
                    _buildGoldButton(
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

  Widget _buildGoldButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          gradient: GradientsManager.mainGoldGradient(context),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropdownField({
    required String label,
    required String? value,
    required String hint,
    bool isLoading = false,
    bool enabled = true,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        SizedBox(height: 4.h),
        InkWell(
          onTap: enabled && !isLoading ? onTap : null,
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 10.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: enabled
                      ? const Color(0xFFD2B095).withValues(alpha: 0.6)
                      : Colors.grey.withValues(alpha: 0.3),
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: const Color(0xFFD2B095).withValues(alpha: 0.6),
                ),
                borderRadius: BorderRadius.circular(8.r),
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
                            fontSize: 12.sp,
                            color: ColorsManager.secondaryText(context),
                          ),
                        )
                      : Text(
                          value ?? hint,
                          style: TextStyle(
                            fontSize: 12.sp,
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
                    width: 14.w,
                    height: 14.h,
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
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Color(0xFFB49076),
              size: 48,
            ),
            SizedBox(height: 12.h),
            Text(
              S.of(context).alertCreated,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              S.of(context).alertCreatedDesc,
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorsManager.secondaryText(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // return Column(
    //   crossAxisAlignment: CrossAxisAlignment.start,
    //   children: [
    //     SizedBox(height: 8.h),
    //     Text(
    //       S.of(context).createAlertDesc,
    //       style: TextStyle(
    //         fontSize: 12.sp,
    //         color: ColorsManager.secondaryText(context),
    //       ),
    //     ),
    //     SizedBox(height: 14.h),
    //     _dropdownField(
    //       label: S.of(context).carMake,
    //       value: _selectedMake,
    //       hint: S.of(context).selectCarMake,
    //       isLoading: _loadingMakes,
    //       onTap: _showCarMakeSheet,
    //     ),
    //     SizedBox(height: 10.h),
    //     _dropdownField(
    //       label: S.of(context).carModel,
    //       value: _selectedModel,
    //       hint: S.of(context).selectCarModel,
    //       isLoading: _loadingModels,
    //       enabled: _selectedMake != null,
    //       onTap: () => _showSimpleSheet(
    //         title: S.of(context).carModel,
    //         options: _carModelNames,
    //         selected: _selectedModel,
    //         onSelect: (v) {
    //           setState(() {
    //             _selectedModel = v;
    //             _selectedTrim = null;
    //             _carTrimNames = [];
    //           });
    //           _loadCarTrims(v);
    //         },
    //         onClear: () => setState(() {
    //           _selectedModel = null;
    //           _selectedTrim = null;
    //           _carTrimNames = [];
    //         }),
    //       ),
    //     ),
    //     SizedBox(height: 10.h),
    //     _dropdownField(
    //       label: S.of(context).carTrim,
    //       value: _selectedTrim,
    //       hint: S.of(context).selectCarTrim,
    //       isLoading: _loadingTrims,
    //       enabled: _selectedModel != null,
    //       onTap: () => _showSimpleSheet(
    //         title: S.of(context).carTrim,
    //         options: _carTrimNames,
    //         selected: _selectedTrim,
    //         onSelect: (v) => setState(() => _selectedTrim = v),
    //         onClear: () => setState(() => _selectedTrim = null),
    //       ),
    //     ),
    //     SizedBox(height: 10.h),
    //     _dropdownField(
    //       label: S.of(context).modelYear,
    //       value: _selectedYear,
    //       hint: S.of(context).selectModelYear,
    //       onTap: () => _showSimpleSheet(
    //         title: S.of(context).modelYear,
    //         options: _yearList,
    //         selected: _selectedYear,
    //         onSelect: (v) => setState(() => _selectedYear = v),
    //         onClear: () => setState(() => _selectedYear = null),
    //       ),
    //     ),
    //     SizedBox(height: 10.h),
    //     Text(
    //       S.of(context).maxPriceAed,
    //       style: TextStyle(
    //         fontSize: 12.sp,
    //         fontWeight: FontWeight.w600,
    //         color: Theme.of(context).textTheme.bodyLarge?.color,
    //       ),
    //     ),
    //     SizedBox(height: 4.h),
    //     TextField(
    //       controller: _priceCtrl,
    //       keyboardType: TextInputType.number,
    //       style: TextStyle(fontSize: 13.sp),
    //       inputFormatters: [
    //         FilteringTextInputFormatter.digitsOnly,
    //         ThousandsSeparatorInputFormatter(),
    //       ],
    //       decoration: InputDecoration(
    //         hintText:
    //             '15,000', // ← was S.of(context).pricePlaceholder — update that translation string too if it hardcodes "15000"
    //         hintStyle: TextStyle(
    //           fontSize: 12.sp,
    //           color: ColorsManager.secondaryText(context),
    //           fontStyle: FontStyle.italic,
    //         ),
    //         filled: true,
    //         fillColor: Theme.of(context).scaffoldBackgroundColor,
    //         contentPadding: EdgeInsets.symmetric(
    //           horizontal: 12.w,
    //           vertical: 8.h,
    //         ),
    //         border: OutlineInputBorder(
    //           borderRadius: BorderRadius.circular(8.r),
    //           borderSide: BorderSide(
    //             color: const Color(0xFFD2B095).withValues(alpha: 0.6),
    //           ),
    //         ),
    //         enabledBorder: OutlineInputBorder(
    //           borderRadius: BorderRadius.circular(8.r),
    //           borderSide: BorderSide(
    //             color: const Color(0xFFD2B095).withValues(alpha: 0.6),
    //           ),
    //         ),
    //         focusedBorder: OutlineInputBorder(
    //           borderRadius: BorderRadius.circular(8.r),
    //           borderSide: const BorderSide(
    //             color: Color(0xFFB49076),
    //             width: 1.5,
    //           ),
    //         ),
    //       ),
    //     ),
    //     SizedBox(height: 16.h),
    //     _loading
    //         ? const Center(child: CircularProgressIndicator())
    //         : _buildGoldButton(
    //             label: S.of(context).createAlert,
    //             onTap: _submit,
    //           ),
    //     SizedBox(height: 16.h),
    //   ],
    // );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8.h),
        Text(
          S.of(context).offerPrice, // ✅ العنوان الجديد بدل "Alert"
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          S.of(context).createAlertDesc,
          style: TextStyle(
            fontSize: 12.sp,
            color: ColorsManager.secondaryText(context),
          ),
        ),
        SizedBox(height: 14.h),

        // ✅ السعر أول حقل + علامة مميزة (Required)
        Row(
          children: [
            Text(
              S.of(context).maxPriceAed,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                S.of(context).priceRequired,
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        TextField(
          controller: _priceCtrl,
          autofocus: true, // ✅ الكيبورد يفتح على السعر مباشرة
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: 13.sp),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            ThousandsSeparatorInputFormatter(),
          ],
          decoration: InputDecoration(
            hintText: '15,000',
            hintStyle: TextStyle(
              fontSize: 12.sp,
              color: ColorsManager.secondaryText(context),
              fontStyle: FontStyle.italic,
            ),
            filled: true,
            fillColor: Theme.of(context).scaffoldBackgroundColor,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 8.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: const Color(0xFFB49076),
                width: 1.5,
              ),
            ), // ✅ حدّ غولد أوضح لإنه الحقل المهم
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(
                color: const Color(0xFFB49076),
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: const BorderSide(color: Color(0xFFB49076), width: 2),
            ),
          ),
        ),
        SizedBox(height: 16.h),

        // باقي الحقول (متعبّية تلقائيًا من البوست)
        _dropdownField(
          label: S.of(context).carMake,
          value: _selectedMake,
          hint: S.of(context).selectCarMake,
          isLoading: _loadingMakes,
          onTap: _showCarMakeSheet,
        ),
        SizedBox(height: 10.h),
        _dropdownField(
          label: S.of(context).carModel,
          value: _selectedModel,
          hint: S.of(context).selectCarModel,
          isLoading: _loadingModels,
          enabled: _selectedMake != null,
          onTap: () => _showSimpleSheet(
            title: S.of(context).carModel,
            options: _carModelNames,
            selected: _selectedModel,
            onSelect: (v) {
              setState(() {
                _selectedModel = v;
                _selectedTrim = null;
                _carTrimNames = [];
              });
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
        _dropdownField(
          label: S.of(context).carTrim,
          value: _selectedTrim,
          hint: S.of(context).selectCarTrim,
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
        _dropdownField(
          label: S.of(context).modelYear,
          value: _selectedYear,
          hint: S.of(context).selectModelYear,
          onTap: () => _showSimpleSheet(
            title: S.of(context).modelYear,
            options: _yearList,
            selected: _selectedYear,
            onSelect: (v) => setState(() => _selectedYear = v),
            onClear: () => setState(() => _selectedYear = null),
          ),
        ),

        SizedBox(height: 16.h),
        _loading
            ? const Center(child: CircularProgressIndicator())
            : _buildGoldButton(
                label: S.of(context).createAlert,
                onTap: _submit,
              ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

// ─── Save as Image panel (inside parentAlertForPost sheet) ───────────────────
class _SaveAsImagePanel extends StatefulWidget {
  final BuildContext outerContext;
  final BuildContext sheetContext;
  final GlobalKey repaintKey;
  final int postId;

  const _SaveAsImagePanel({
    required this.outerContext,
    required this.sheetContext,
    required this.repaintKey,
    required this.postId,
  });

  @override
  State<_SaveAsImagePanel> createState() => _SaveAsImagePanelState();
}

class _SaveAsImagePanelState extends State<_SaveAsImagePanel> {
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    // Capture while sheet is still open so the card is in the tree
    await PostImageSaver.captureAndSave(
      widget.outerContext,
      widget.repaintKey,
      'post_${widget.postId}',
    );
    setState(() => _saving = false);
    if (widget.sheetContext.mounted) {
      Navigator.of(widget.sheetContext).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.image_outlined, size: 56, color: Colors.grey.shade400),
        SizedBox(height: 12.h),
        Text(
          'Save this ad exactly as it appears on screen.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
        ),
        SizedBox(height: 20.h),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: GradientsManager.mainGoldGradient(context),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Icon(Icons.download_rounded, color: Colors.black),
            label: Text(
              _saving ? 'Saving...' : 'Save as Image',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.black,
              elevation: 0,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.symmetric(vertical: 13.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
