import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../routing/routes.dart';
import '../theming/colors.dart';

class DamarotaLogo extends StatelessWidget {
  const DamarotaLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        const Spacer(),
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: isDark
                ? const [
                    Color(0xFF7C6536), // ذهبي ترابي داكن

                    Color(0xFFD4B66C), // ذهبي ناعم وسط

                    Color(0xFF7C6536), // ذهبي ترابي داكن
                  ]
                : const [
                    //   Color(0xFFDDD4CA), // ذهبي غامق من اليسار

                    //   Color(0xFFE0CDB5), // ذهبي ساطع في المنتصف

                    // Color(0xFFDDD4CA), // ذهبي غامق من اليمين
                    Color(0xFF7C6536), // ذهبي ترابي داكن

                    Color(0xFFD4B66C), // ذهبي ناعم وسط

                    Color(0xFF7C6536), // ذهبي ترابي داكن
                  ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          blendMode: BlendMode.srcIn,
          child: Image.asset(
            'assets/images/damarotaLogo2.png',
            width: 300.w,
            height: 200.h,
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

class DamarotaAppBarLogo extends StatelessWidget {
  const DamarotaAppBarLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 7.w),
        GestureDetector(
          onTap: () =>
              Navigator.pushReplacementNamed(context, Routes.homeScreen),
          child: Image.asset(
            "assets/images/logofinal.png",
            height: 65.h,
            width: 100.w,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );

    // width: 80.w,

    // fit: BoxFit.contain,
  }
}

// class DamarotaAppBarLogo extends StatelessWidget {

//   const DamarotaAppBarLogo({super.key});

//

//   @override

//   Widget build(BuildContext context) {

//     final isDark = Theme.of(context).brightness == Brightness.dark;

//

//     return ShaderMask(

//       shaderCallback: (bounds) => LinearGradient(

//         colors: isDark

//             ? const [

//           Color(0xFF7C6536), // ذهبي ترابي داكن

//           Color(0xFFD4B66C), // ذهبي ناعم وسط

//           Color(0xFF7C6536),

//         ]

//             : const [

//           Color(0xFF9A7F49), // ذهبي ترابي داكن من اليسار

//           Color(0xFFD4B66C), // ذهبي ناعم وسط

//           Color(0xFF9A7F49), // ذهبي ترابي داكن من اليمين

//         ],

//         begin: Alignment.centerLeft,

//         end: Alignment.centerRight,

//       ).createShader(bounds),

//       blendMode: BlendMode.srcIn,

//       child: Image.asset(

//         "assets/images/sub_logo.png",

//         height: 55.h,

//         width: 80.w,

//       ),

//     );

//   }

// }

class DamarotaAppBarfullLogo extends StatelessWidget {
  final bool? withouttext;

  const DamarotaAppBarfullLogo({super.key, this.withouttext = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // الشعار الأيسر (صغير)

        // Image.asset(

        //   "assets/images/enn_logo.png",

        //   height: 35.h,

        //   width: 50.w,

        //   fit: BoxFit.contain,

        //   color: Theme.of(context).textTheme.bodyLarge!.color,

        //

        // ),
        if (!withouttext!)
          Image.asset(
            "assets/englash_name.png",
            height: 55.h,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
            width: MediaQuery.of(context).size.width * 0.15,
            fit: BoxFit.contain,
          ),

        SizedBox(width: 20.w),

        // الشعار الأوسط (كبير)
        GestureDetector(
          onTap: () =>
              Navigator.pushReplacementNamed(context, Routes.homeScreen),
          child: Image.asset(
            "assets/images/logofinal.png",
            height: 55.h,
            width: MediaQuery.of(context).size.width / 2.2,
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(width: 20.w),

        // الشعار الأيمن (صغير)
        if (!withouttext!)
          Image.asset(
            "assets/arabic.png",
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
            height: 55.h,
            width: MediaQuery.of(context).size.width * 0.15,
            fit: BoxFit.contain,
          ),

        // Image.asset(

        //   "assets/images/arr_logo.png",

        //   height: 35.h,

        //   width: 50.w,

        //   fit: BoxFit.contain,

        //   color: Theme.of(context).textTheme.bodyLarge!.color,

        // ),
      ],
    );
  }
}



// class DamarotaAppBarfullLogo extends StatelessWidget {

//   const DamarotaAppBarfullLogo({super.key});

//

//   @override

//   Widget build(BuildContext context) {

//     final isDark = Theme.of(context).brightness == Brightness.dark;

//

//     return ShaderMask(

//       shaderCallback: (bounds) => LinearGradient(

//         colors: isDark

//             ? const [

//           Color(0xFF7C6536), // ذهبي ترابي داكن

//           Color(0xFFD4B66C), // ذهبي ناعم وسط

//           Color(0xFF7C6536),

//         ]

//             : const [

//           Color(0xFF7C6536), // ذهبي ترابي داكن

//           Color(0xFFD4B66C), // ذهبي ناعم وسط

//           Color(0xFF7C6536), // ذهبي ترابي داكن

//         ],

//         begin: Alignment.centerLeft,

//         end: Alignment.centerRight,

//       ).createShader(bounds),

//       blendMode: BlendMode.srcIn,

//       child: Image.asset(

//         "assets/images/full_logo3.png",

//         height: 55.h,

//         width: MediaQuery.of(context).size.width /1.5,

//       ),

//     );

//   }

// } 

