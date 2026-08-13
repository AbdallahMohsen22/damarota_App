import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theming/colors.dart';
import '../theming/gradientscolor.dart';
import '../theming/styles.dart';

void showFutureMultiSelectBottomSheet({
  required BuildContext context,
  required String label,
  required Future<List<String>> futureOptions,
  required List<String> selectedValues,
  required Function(List<String>) onChanged,
}) {
  List<String> tempSelected = List.from(selectedValues);
  bool showErrorMessage = false;
  String searchText = '';

  showModalBottomSheet(
    isScrollControlled: true,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setBottomSheetState) {
          return FutureBuilder<List<String>>(
            future: futureOptions,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: CupertinoActivityIndicator()),
                );
              } else if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: Text('No options available.')),
                );
              }

              List<String> fullOptions = ['All', ...snapshot.data!];
              List<String> filteredOptions = fullOptions
                  .where((opt) =>
                  opt.toLowerCase().contains(searchText.toLowerCase()))
                  .toList();

              return Container(
                height: MediaQuery.of(context).size.height * 0.75,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(label, style: TextStyles.font18BlackBold(context)),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        setBottomSheetState(() {
                          searchText = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    if (showErrorMessage)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            SizedBox(width: 16),
                            Icon(Icons.error_outline, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Please select at least one option',
                                style: TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredOptions.length,
                        itemBuilder: (context, index) {
                          final option = filteredOptions[index];
                          final isSelected = tempSelected.contains(option);

                          return CheckboxListTile(
                            title: Text(option),
                            value: isSelected,
                            onChanged: (bool? value) {
                              setBottomSheetState(() {
                                showErrorMessage = false;
                                if (option == 'All') {
                                  if (value == true) {
                                    tempSelected = List.from(fullOptions);
                                  } else {
                                    tempSelected.clear();
                                  }
                                } else {
                                  if (value == true) {
                                    tempSelected.add(option);
                                    bool allSelected = fullOptions
                                        .where((e) => e != 'All')
                                        .every((opt) => tempSelected.contains(opt));
                                    if (allSelected && !tempSelected.contains('All')) {
                                      tempSelected.add('All');
                                    }
                                  } else {
                                    tempSelected.remove(option);
                                    tempSelected.remove('All');
                                  }
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all<Color>(Colors.grey),
                            padding: WidgetStateProperty.all(
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          decoration: BoxDecoration(
                            gradient: GradientsManager.mainGoldGradient(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(Colors.transparent),

                              // backgroundColor: WidgetStateProperty.all<Color>(ColorsManager.mainBlue(context)),
                              padding: WidgetStateProperty.all(
                                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                              shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                            onPressed: () {
                              if (tempSelected.isEmpty) {
                                setBottomSheetState(() => showErrorMessage = true);
                              } else {
                                onChanged(tempSelected);
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  );
}
