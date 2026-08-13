import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/post_thumbnail_cubit.dart';
import '../model/post_model.dart';
import '../post_view.dart';
import '../../sub_categories/sub_category_screen.dart';

/// ✅ السبب الحقيقي للفراغ: في كل محاولة فاتت كنت بفرض ارتفاع الشاشة
/// بالكامل (Scaffold كامل الشاشة / SizedBox بارتفاع الشاشة / PageView) -
/// فكان لازم يفضل فراغ تحت المحتوى القصير. الحل الصحيح: مفيش أي فرض
/// ارتفاع خالص. بنسيب البوست ياخد ارتفاع محتواه الطبيعي فقط جوه
/// showModalBottomSheet عادي (بدون SizedBox / DraggableScrollableSheet) -
/// فالشيت نفسه بيطلع بارتفاع المحتوى بالظبط، مفيش فراغ تحته أبداً.
void showFullPostOverlay(
  BuildContext context, {
  required List<Post> posts,
  required int initialIndex,
  bool isProfile = false,
  bool isvisitor = false,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    enableDrag: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    // ✅ أهم سطر: نحدد أقصى ارتفاع مسموح بيه (تحسبًا لبوست طويل جدًا)
    // لكن من غير ما نفرض ارتفاع ثابت - فلو المحتوى أقصر، الشيت بياخد
    // طول المحتوى نفسه فقط.
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.94,
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          // ✅ مفيش SizedBox ولا ConstrainedBox بارتفاع مفروض هنا خالص
          child: BlocProvider(
            create: (_) => PostThumbnailCubit(dio),
            child: PostView(
              index: initialIndex,
              listLenth: posts.length,
              postModel: posts[initialIndex],
              postsToShow: posts,
              isProfile: isProfile,
              isvisitor: isvisitor,
            ),
          ),
        ),
      );
    },
  );
}
