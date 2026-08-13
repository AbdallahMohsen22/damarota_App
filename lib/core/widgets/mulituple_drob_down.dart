import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';

import '../../generated/l10n.dart';
import '../theming/colors.dart';
import '../theming/styles.dart';

class MultipleDrobDown extends StatelessWidget {
  final List<String> selectedValues;
  final List<String> options;
  final ValueChanged<List<String>> onChanged;
  final TextStyle? selectedValuesStyle;
  final bool isLoading;
  final bool isEnabled;
  bool? fill;
  final String label;
  final bool showSelectAll;
  final String confirmButtonLabel;
  final String placeholder;

  MultipleDrobDown({
    Key? key,
    required this.selectedValues,
    required this.options,
    required this.onChanged,
    required this.label,
    this.fill,
    this.selectedValuesStyle,
    this.isLoading = false,
    this.isEnabled = true,
    this.showSelectAll = false,
    this.confirmButtonLabel = 'Confirm',
    this.placeholder = 'Select',
  }) : super(key: key);

  void _showSelectionBottomSheet(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (ctx) {
        return _MultiSelectBottomSheet(
          label: label,
          options: options,
          initialSelected: selectedValues,
          onChanged: onChanged,
          showSelectAll: showSelectAll,
          confirmButtonLabel: confirmButtonLabel,
          bottomPadding: bottomPadding,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive = isEnabled && !isLoading;
    final displayText =
        selectedValues.isEmpty ? placeholder : selectedValues.join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 4.h),
          child: Text(
            label,
            style: TextStyles.font14LightGrayRegular(context),
          ),
        ),
        InkWell(
          onTap:
              isInteractive ? () => _showSelectionBottomSheet(context) : null,
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: isEnabled
                      ? ColorsManager.lighterGray(context)
                      : ColorsManager.lighterGray(context).withOpacity(0.6),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: ColorsManager.deepGold(context),
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              fillColor: fill == null
                  ? (isEnabled
                      ? ColorsManager.moreLightGray(context)
                      : ColorsManager.moreLightGray(context).withOpacity(0.55))
                  : Colors.transparent,
              filled: fill ?? true,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isLoading ? 'Loading...' : displayText,
                    style: !isEnabled
                        ? TextStyles.font14LightGrayRegular(context)
                            .copyWith(color: Colors.grey.shade400)
                        : selectedValues.isEmpty
                            ? TextStyles.font14LightGrayRegular(context)
                            : TextStyles.font14DarkBlueMedium(context),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isLoading)
                  SizedBox(
                    width: 18.w,
                    height: 18.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorsManager.deepGold(context),
                    ),
                  )
                else
                  Icon(
                    Icons.arrow_drop_down,
                    color: isEnabled
                        ? ColorsManager.lighterGray(context)
                        : ColorsManager.lighterGray(context).withOpacity(0.6),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Stateful bottom sheet content — matches web MultiSelectField.jsx exactly.
/// Selections are applied immediately (like the web), Confirm just closes.
class _MultiSelectBottomSheet extends StatefulWidget {
  final String label;
  final List<String> options;
  final List<String> initialSelected;
  final ValueChanged<List<String>> onChanged;
  final bool showSelectAll;
  final String confirmButtonLabel;
  final double bottomPadding;

  const _MultiSelectBottomSheet({
    required this.label,
    required this.options,
    required this.initialSelected,
    required this.onChanged,
    required this.showSelectAll,
    required this.confirmButtonLabel,
    required this.bottomPadding,
  });

  @override
  State<_MultiSelectBottomSheet> createState() =>
      _MultiSelectBottomSheetState();
}

class _MultiSelectBottomSheetState extends State<_MultiSelectBottomSheet> {
  late List<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List<String>.from(widget.initialSelected);
  }

  void _toggle(String opt) {
    setState(() {
      if (_selected.contains(opt)) {
        _selected.remove(opt);
      } else {
        _selected.add(opt);
      }
    });
    widget.onChanged(List<String>.from(_selected));
  }

  void _selectAll() {
    setState(() {
      _selected = List<String>.from(widget.options);
    });
    widget.onChanged(List<String>.from(_selected));
  }

  void _clearAll() {
    setState(() {
      _selected.clear();
    });
    widget.onChanged([]);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              widget.label,
              style: TextStyles.font14BlackBold(context),
            ),
          ),
          // Select all / Clear all — text buttons (matches web)
          if (widget.showSelectAll && widget.options.length > 1) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _selectAll,
                    child: Text(
                      // 'Select all',
                      S.of(context).selectAll,
                      style: TextStyle(
                        // color: ColorsManager.deepGold(context),
                        foreground: ColorsManager.deepGoldPaint(context),

                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _clearAll,
                    child: Text(
                      'Clear all',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 6.h),
          ],
          Divider(height: 1, color: Colors.grey[300]),
          // Options list
          Expanded(
            child: ListView.builder(
              itemCount: widget.options.length,
              itemBuilder: (context, index) {
                final option = widget.options[index];
                final isSelected = _selected.contains(option);
                return InkWell(
                  onTap: () => _toggle(option),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: isSelected,
                            activeColor: ColorsManager.deepGold(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3),
                            ),
                            side: BorderSide(color: Colors.grey[400]!),
                            onChanged: (_) => _toggle(option),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyles.font14DarkBlueMedium(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Confirm button — sticky at bottom (matches web)
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey[200]!),
              ),
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            padding: EdgeInsets.fromLTRB(
                16.w, 8.h, 16.w, 12.h + widget.bottomPadding),
            child: Container(
              width: double.infinity,
              height: 44.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  widget.confirmButtonLabel,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MultiCountrySelection extends StatefulWidget {
  final List<Country> countries;
  final List<String> selectedCountries;
  final Function(List<String>) onChanged;

  const MultiCountrySelection({
    Key? key,
    required this.countries,
    required this.selectedCountries,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<MultiCountrySelection> createState() => _MultiCountrySelectionState();
}

class _MultiCountrySelectionState extends State<MultiCountrySelection> {
  final TextEditingController _searchController = TextEditingController();
  List<Country> _filteredCountries = [];
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _filteredCountries = widget.countries
          .where((country) => country.name
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    });
  }

  void _onCountrySelected(String countryName, bool? value) {
    final updatedSelection = List<String>.from(widget.selectedCountries);
    if (value == true) {
      updatedSelection.add(countryName);
    } else {
      updatedSelection.remove(countryName);
    }
    widget.onChanged(updatedSelection);
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _toggleDropdown,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.selectedCountries.isEmpty
                          ? 'Select countries...'
                          : widget.selectedCountries.join(', '),
                      style: const TextStyle(fontSize: 16),
                    ),
                    Icon(
                      _isDropdownOpen
                          ? Icons.arrow_drop_up
                          : Icons.arrow_drop_down,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isDropdownOpen)
            Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search countries...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      itemCount: _filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = _filteredCountries[index];
                        final countryName = country.name;
                        final isSelected =
                            widget.selectedCountries.contains(countryName);

                        return CheckboxListTile(
                          title: Row(
                            children: [
                              Text(
                                _getFlagEmoji(country.code),
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 10),
                              Text(countryName),
                            ],
                          ),
                          subtitle: Text('+${country.dialCode}'),
                          value: isSelected,
                          onChanged: (bool? value) {
                            _onCountrySelected(countryName, value);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          if (widget.selectedCountries.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Selected Countries:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.selectedCountries.length,
                itemBuilder: (context, index) {
                  final country = widget.selectedCountries[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Chip(
                      label: Text(country),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {
                        _onCountrySelected(country, false);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getFlagEmoji(String countryCode) {
    const int flagOffset = 0x1F1E6;
    const int asciiOffset = 0x41;

    final int firstChar = countryCode.codeUnitAt(0) - asciiOffset + flagOffset;
    final int secondChar = countryCode.codeUnitAt(1) - asciiOffset + flagOffset;

    return String.fromCharCode(firstChar) + String.fromCharCode(secondChar);
  }
}
