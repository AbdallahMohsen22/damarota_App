




import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/networking/api_constants.dart';
import '../carMake/carMake_model.dart';
// Old EditPostCubit import removed during post_form refactor.
// import '../edit_post/cuibt/edit_post_cuibt.dart';

class CarMakeDialog extends StatefulWidget {
  final List<CarMake> carMakes;
  final CarMake? initialValue;

  const CarMakeDialog({
    Key? key,
    required this.carMakes,
    this.initialValue,
  }) : super(key: key);

  @override
  State<CarMakeDialog> createState() => _CarMakeDialogState();
}

class _CarMakeDialogState extends State<CarMakeDialog> {
  late List<CarMake> filteredList;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    filteredList = widget.carMakes;
  }

  void filterList(String query) {
    setState(() {
      filteredList = widget.carMakes
          .where((item) => item.name?.toLowerCase().contains(query.toLowerCase()) ?? false)
          .toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: SizedBox(
        width: media.width, // العرض كامل الشاشة
        height: media.height * 0.8, // 80% من ارتفاع الشاشة
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: searchController,
                onChanged: filterList,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Search Car Make",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: filteredList.isEmpty
                  ? const Center(child: Text("No results found."))
                  : ListView.separated(
                padding: const EdgeInsets.all(8),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final carMake = filteredList[index];
                  return ListTile(
                    leading: carMake.image != null && carMake.image!.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: '${ApiConstants.imageApi}${carMake.image}',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    )
                        : const Icon(Icons.car_repair),
                    title: Text(carMake.name ?? "Unknown"),
                    subtitle: Text("ID: ${carMake.id}"),
                    trailing: widget.initialValue?.id == carMake.id
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () {
                      Navigator.of(context).pop(carMake);
                     // EditPostCubit.get(context)?.updatecarMakeValue(carMake.name);
                      print("carMake.name....Dialog........${carMake.name}");
                    }
                  );
                },
                separatorBuilder: (_, __) => const Divider(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



/*

  String? carMakeValue;
  void updatecarMakeValue(String? value) {
    carMakeValue = value;
    print("carMakeValue....cubit........${carMakeValue}");

  }


  String? carModelValue;
  void updatecarModelValue(String? value) {
    carModelValue = value;
    print("carModelValue....cubit........${carModelValue}");

  }


  String? carTrimValue;
  void updatecarTrimValue(String? value) {
    carTrimValue = value;
    print("carTrimValue....cubit........${carTrimValue}");
  }
 */