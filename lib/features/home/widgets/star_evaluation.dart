// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../core/theming/colors.dart';
// import '../cubit/UserEvaluation_cubit/Userevaluation_cubit.dart';
// import '../cubit/UserEvaluation_cubit/Userevaluation_state.dart';

// class StarEvaluationWidget extends StatefulWidget {
//   final String? userId;

//   const StarEvaluationWidget({
//     Key? key,
//     this.userId,
//   }) : super(key: key);

//   @override
//   State<StarEvaluationWidget> createState() => _StarEvaluationWidgetState();
// }

// class _StarEvaluationWidgetState extends State<StarEvaluationWidget> {
//   int selectedStars = 0;
//   bool hasLoadedInitialValue = false;

//   void _sendEvaluation(int stars,BuildContext context) async {
//     if (widget.userId == null) {
//       Constants.showToast(msg: "Please log in to submit your evaluation.");
//       return;
//     }

//     setState(() {
//       selectedStars = stars;
//     });

//     final cubit = context.read<UserEvaluationCubit>();
//     await cubit.addOrUpdateEvaluation(widget.userId!, stars);
//     Constants.showToast(msg: "Thank you for your evaluation!.");

//   }

//   @override
//   void initState() {
//     super.initState();
//     // لا تبدأ الطلب إذا لم يكن المستخدم مسجلاً
//     if (widget.userId != null) {
//       context.read<UserEvaluationCubit>().fetchEvaluationByUserId(widget.userId!);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // إن لم يكن هناك معرف مستخدم، فقط أظهر النجوم بدون Bloc
//     if (widget.userId == null) {
//       return _buildStars();
//     }

//     return BlocConsumer<UserEvaluationCubit, UserEvaluationState>(
//       listener: (context, state) {
//         if (state is UserEvaluationLoaded && !hasLoadedInitialValue) {
//           setState(() {
//             selectedStars = state.evaluation;
//             hasLoadedInitialValue = true;
//           });
//         }
//       },
//       builder: (context, state) {
//         if (state is UserEvaluationLoading && !hasLoadedInitialValue) {
//           return  CircularProgressIndicator(color: ColorsManager.deepGold(context));
//         }
//         // ✅ دائماً عرض النجوم
//         return _buildStars();
//       },
//     );

//   }

//   Widget _buildStars() {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: ColorsManager.darkBlue(context),
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: List.generate(5, (index) {
//           return IconButton(
//             onPressed: () => _sendEvaluation(index + 1,context),
//             icon: Icon(
//               Icons.star,
//               color: index < selectedStars ? ColorsManager.deepGold(context) : Colors.white,
//               size: 30,
//             ),
//           );
//         }),
//       ),
//     );
//   }
// }

import 'package:damarota_new/core/shared_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theming/colors.dart';
import '../cubit/UserEvaluation_cubit/Userevaluation_cubit.dart';
import '../cubit/UserEvaluation_cubit/Userevaluation_state.dart';

class StarEvaluationWidget extends StatefulWidget {
  final String? userId;
  const StarEvaluationWidget({Key? key, this.userId}) : super(key: key);

  @override
  State<StarEvaluationWidget> createState() => _StarEvaluationWidgetState();
}

class _StarEvaluationWidgetState extends State<StarEvaluationWidget> {
  int selectedStars = 0;
  bool hasLoadedInitialValue = false;

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  void _sendEvaluation(int stars, BuildContext context) async {
    if (widget.userId == null) {
      Constants.showToast(msg: 'Please log in to submit your evaluation.');
      return;
    }
    setState(() => selectedStars = stars);
    await context
        .read<UserEvaluationCubit>()
        .addOrUpdateEvaluation(widget.userId!, stars);
    Constants.showToast(msg: 'Thank you for your evaluation!');
  }

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      context
          .read<UserEvaluationCubit>()
          .fetchEvaluationByUserId(widget.userId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userId == null) return _buildStars(context);

    return BlocConsumer<UserEvaluationCubit, UserEvaluationState>(
      listener: (context, state) {
        if (state is UserEvaluationLoaded && !hasLoadedInitialValue) {
          setState(() {
            selectedStars = state.evaluation;
            hasLoadedInitialValue = true;
          });
        }
      },
      builder: (context, state) {
        if (state is UserEvaluationLoading && !hasLoadedInitialValue) {
          return SizedBox(
            height: 36.h,
            child: Center(
              child: SizedBox(
                width: 18.w,
                height: 18.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB49076)),
                ),
              ),
            ),
          );
        }
        return _buildStars(context);
      },
    );
  }

  Widget _buildStars(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        // color: ColorsManager.sofltGoldGrey(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFD2B095).withOpacity(0.35),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        // mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final filled = index < selectedStars;
          return GestureDetector(
            onTap: () => _sendEvaluation(index + 1, context),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: ShaderMask(
                shaderCallback: (bounds) => filled
                    ? _gradient.createShader(bounds)
                    : LinearGradient(
                        colors: [
                          ColorsManager.lightGray(context),
                          ColorsManager.lightGray(context),
                        ],
                      ).createShader(bounds),
                child: Icon(
                  filled ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 28.sp,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
