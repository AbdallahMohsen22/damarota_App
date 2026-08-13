import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';

class CountrySearchDropdown extends StatefulWidget {
  final String? selectedValue;
  final String label;
  final List<Country> countries;
  final Function(String?) onChanged;

  const CountrySearchDropdown({
    super.key,
    this.selectedValue,
    required this.label,
    required this.countries,
    required this.onChanged,
  });

  @override
  State<CountrySearchDropdown> createState() => _CountrySearchDropdownState();
}

class _CountrySearchDropdownState extends State<CountrySearchDropdown> {
  final TextEditingController _searchController = TextEditingController();
  List<Country> _filteredCountries = [];
  String? _selectedCountryName;
  String? _selectedCountryFlag;

  @override
  void initState() {
    super.initState();
    _filteredCountries = widget.countries;
    _selectedCountryName = widget.selectedValue;

    // Set initial flag if a country is selected
    if (_selectedCountryName != null) {
      final selectedCountry = widget.countries.firstWhere(
        (country) => country.name == _selectedCountryName,
        orElse: () => widget.countries.first,
      );
      _selectedCountryFlag = selectedCountry.flag;
    }
  }

  void _filterCountries(String query) {
    setState(() {
      _filteredCountries = widget.countries
          .where((country) =>
              country.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.0.w),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search for a country...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 10.h,
                      horizontal: 12.w,
                    ),
                  ),
                  onChanged: _filterCountries,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredCountries.length,
                  itemBuilder: (context, index) {
                    final country = _filteredCountries[index];
                    return ListTile(
                      leading: Text(
                        country.flag,
                        style: TextStyle(fontSize: 24.sp),
                      ),
                      title: Text(country.name),
                      onTap: () {
                        setState(() {
                          _selectedCountryName = country.name;
                          _selectedCountryFlag = country.flag;
                        });
                        widget.onChanged(country.name);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      // Reset search when modal is closed
      _searchController.clear();
      _filterCountries('');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   widget.label,
        //   style: TextStyles.font14BlackBold,
        // ),
        // verticalSpace(8),
        GestureDetector(
          onTap: _showCountryPicker,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Row(
              children: [
                if (_selectedCountryFlag != null)
                  Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: Text(
                      _selectedCountryFlag!,
                      style: TextStyle(fontSize: 24.sp),
                    ),
                  ),
                Expanded(
                  child: Text(
                    _selectedCountryName ?? 'Select Country',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: _selectedCountryName == null
                          ? Colors.grey[600]
                          : Colors.black,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
