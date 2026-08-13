// import 'package:damarota_new/features/share/sharedcolor.dart';
// import 'package:flutter/material.dart';
// import '../../core/theming/colors.dart';
//
//
// class GoldCopperColorsScreen extends StatelessWidget {
//   final Map<String, Color> allColors = {
//     // ... جميع الألوان كما في السابق
//     'accentblue' : ColorsManager.accentblue,
//     'darkBlue' : ColorsManager.darkBlue,
//     'mainBlue': ColorsManager.mainBlue,
//     'Gold': ColorsManager.gold,
//     'Light Gold': ColorsManager.lightGold,
//     'Deep Gold': ColorsManager.deepGold,
//     'Metallic Gold': ColorsManager.metallicGold,
//     'Soft Gold': ColorsManager.softGold,
//     'Antique Gold': ColorsManager.antiqueGold,
//     'Rich Gold': ColorsManager.richGold,
//     'Rose Gold': ColorsManager.roseGold,
//     'Pale Gold': ColorsManager.paleGold,
//     'Champagne Gold': ColorsManager.champagneGold,
//     'Sunset Gold': ColorsManager.sunsetGold,
//     'Copper': ColorsManager.copper,
//     'Light Copper': ColorsManager.lightCopper,
//     'Deep Copper': ColorsManager.deepCopper,
//     'Antique Copper': ColorsManager.antiqueCopper,
//     'Royal Black': ColorsManager.royalBlack,
//     'Light Black': ColorsManager.lightBlack,
//     'White': ColorsManager.white,
//     'Off White': ColorsManager.offWhite,
//     'Light Off White': ColorsManager.lightOffWhite,
//     'Titanium': ColorsManager.titanium,
//     'Titanium Dark': ColorsManager.titaniumDark,
//     'Gold x Titanium Mix': ColorsManager.goldTitaniumMix,
//   };
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Colors Range')),
//       body: ValueListenableBuilder<Color>(
//         valueListenable: AppTheme.accentColor,
//         builder: (context, selectedColor, _) {
//           return Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: GridView.builder(
//               itemCount: allColors.length,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 12,
//                 mainAxisSpacing: 12,
//                 childAspectRatio: 2,
//               ),
//               itemBuilder: (context, index) {
//                 String colorName = allColors.keys.elementAt(index);
//                 Color colorValue = allColors[colorName]!;
//
//                 bool isSelected = colorValue.value == selectedColor.value;
//
//                 return GestureDetector(
//                   onTap: () {
//                     AppTheme.accentColor.value = colorValue;
//
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text('✅ تم اختيار اللون: $colorName'),
//                         duration: const Duration(seconds: 1),
//                       ),
//                     );
//                   },
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: colorValue,
//                       borderRadius: BorderRadius.circular(12),
//                       border: isSelected
//                           ? Border.all(color: Colors.black, width: 3)
//                           : null,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 4,
//                           offset: const Offset(2, 2),
//                         )
//                       ],
//                     ),
//                     child: Stack(
//                       children: [
//                         Center(
//                           child: Text(
//                             colorName,
//                             style: const TextStyle(
//                               color: Colors.black87,
//                               fontWeight: FontWeight.bold,
//                               shadows: [
//                                 Shadow(color: Colors.white, offset: Offset(1, 1)),
//                               ],
//                             ),
//                           ),
//                         ),
//                         if (isSelected)
//                           const Positioned(
//                             top: 8,
//                             right: 8,
//                             child: Icon(
//                               Icons.check_circle,
//                               color: Colors.white,
//                               size: 24,
//                               shadows: [
//                                 Shadow(
//                                   color: Colors.black,
//                                   blurRadius: 4,
//                                 )
//                               ],
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
