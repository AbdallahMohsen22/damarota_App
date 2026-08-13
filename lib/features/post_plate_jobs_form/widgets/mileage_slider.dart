// import 'package:flutter/material.dart';

// class MileageSlider extends StatelessWidget {
//   const MileageSlider({
//     super.key,
//     required this.label,
//     required this.unit,
//     required this.value,
//     required this.onChanged,
//     this.max = 500000,
//     this.step = 1000,
//   });

//   final String label;
//   final String unit;
//   final double value;
//   final ValueChanged<double> onChanged;
//   final double max;
//   final double step;

//   @override
//   Widget build(BuildContext context) {
//     // Ensure value is within bounds
//     final normalizedValue = value.clamp(0.0, max);
//     final divisions = (max / step).toInt();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (label.isNotEmpty) ...[
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF152A4A), // text-dark-blue
//             ),
//           ),
//           const SizedBox(height: 8),
//         ],
//         Row(
//           children: [
//             Expanded(
//               child: SliderTheme(
//                 data: SliderTheme.of(context).copyWith(
//                   trackHeight: 12.0,
//                   activeTrackColor: const Color(0xFFA57E62), // accent-[#a57e62]
//                   inactiveTrackColor: const Color(0xFFE0E0E0), // bg-[#e0e0e0]
//                   thumbColor: const Color(0xFFA57E62),
//                   overlayColor: const Color(0xFFA57E62).withValues(alpha: 0.2),
//                   thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
//                   trackShape: const RoundedRectSliderTrackShape(),
//                 ),
//                 child: Slider(
//                   value: normalizedValue,
//                   min: 0,
//                   max: max,
//                   divisions: divisions,
//                   onChanged: onChanged,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             SizedBox(
//               width: 80, // min-w-[5rem] equivalent roughly
//               child: Text(
//                 '${normalizedValue.toInt()} $unit',
//                 textAlign: TextAlign.right,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                   color: Color(0xFF242424),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 14.0), // Align with slider track
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 '0',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Color(0xFF757575),
//                 ),
//               ),
//               Text(
//                 '${max.toInt()} $unit',
//                 style: const TextStyle(
//                   fontSize: 12,
//                   color: Color(0xFF757575),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

class MileageSlider extends StatelessWidget {
  const MileageSlider({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.onChanged,
    this.max = 500000,
    this.step = 1000,
  });

  final String label;
  final String unit;
  final double value;
  final ValueChanged<double> onChanged;
  final double max;
  final double step;

  // ✅ NEW: فورمات فاصلة الآلاف للعرض فقط
  String _formatWithCommas(num value) {
    return value.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ensure value is within bounds
    final normalizedValue = value.clamp(0.0, max);
    final divisions = (max / step).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF152A4A), // text-dark-blue
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12.0,
                  activeTrackColor: const Color(0xFFA57E62), // accent-[#a57e62]
                  inactiveTrackColor: const Color(0xFFE0E0E0), // bg-[#e0e0e0]
                  thumbColor: const Color(0xFFA57E62),
                  overlayColor: const Color(0xFFA57E62).withValues(alpha: 0.2),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10.0,
                  ),
                  trackShape: const RoundedRectSliderTrackShape(),
                ),
                child: Slider(
                  value: normalizedValue,
                  min: 0,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90, // ✅ زودتها من 80 لـ 90 عشان تسع الفاصلة
              child: Text(
                // ✅ FIXED: بفاصلة آلاف بدل الرقم الخام
                '${_formatWithCommas(normalizedValue)} $unit',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF242424),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14.0,
          ), // Align with slider track
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '0',
                style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
              ),
              Text(
                // ✅ FIXED: بفاصلة آلاف بدل الرقم الخام (كانت بتظهر 500000)
                '${_formatWithCommas(max)} $unit',
                style: const TextStyle(fontSize: 12, color: Color(0xFF757575)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
