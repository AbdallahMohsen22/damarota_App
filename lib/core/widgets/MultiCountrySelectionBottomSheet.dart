import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';

import '../helpers/spacing.dart';


class MultiCountrySelectionBottomSheet extends StatefulWidget {
  final List<Country> allCountries;
  final List<String> selectedCountries;
  final Function(List<String>) onConfirm;

  const MultiCountrySelectionBottomSheet({
    Key? key,
    required this.allCountries,
    required this.selectedCountries,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<MultiCountrySelectionBottomSheet> createState() =>
      _MultiCountrySelectionBottomSheetState();
}

class _MultiCountrySelectionBottomSheetState
    extends State<MultiCountrySelectionBottomSheet> {
  late List<Country> filteredCountries;
  late List<String> selectedCountries;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    selectedCountries = List.from(widget.selectedCountries);
    filteredCountries = widget.allCountries;
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      filteredCountries = widget.allCountries
          .where((country) => country.name
          .toLowerCase()
          .contains(query.toLowerCase()))
          .toList();
    });
  }

  void _toggleCountrySelection(String countryName) {
    setState(() {
      if (selectedCountries.contains(countryName)) {
        selectedCountries.remove(countryName);
      } else {
        selectedCountries.add(countryName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * (2 / 3),

      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Countries',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            verticalSpace(12),
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search countries...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onChanged: _onSearch,
            ),
            verticalSpace(12),
            Expanded(
              child: ListView.builder(
                itemCount: filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = filteredCountries[index];
                  final isSelected =
                  selectedCountries.contains(country.name);
                  return ListTile(
                    title: Row(
                      children: [
                        Text(_getFlagEmoji(country.code)),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Tooltip(
                            message: country.name,
                            child: Text(
                              country.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        )                    ],
                    ),
                    trailing: Checkbox(
                      value: isSelected,
                      onChanged: (_) => _toggleCountrySelection(country.name),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // زر Clear لإفراغ التحديد
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedCountries.clear();
                    });
                  },
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: Colors.red),
                  ),
                ),

                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    SizedBox(width: 10.w),
                    ElevatedButton(
                      onPressed: () {
                        widget.onConfirm(selectedCountries);
                        Navigator.pop(context);
                      },
                      child: const Text('Confirm'),
                    ),
                  ],
                )
              ],
            ),

          ],
        ),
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