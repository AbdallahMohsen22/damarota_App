// lib/features/chat/widgets/chat_unread_badge_icon.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/shared_constants.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_states.dart';
import '../screens/chat_users_screen.dart';
import '../services/chat_service.dart';

/// أيقونة الشات مع بادج عدد الرسائل غير المقروءة.
/// دي بتستخدم ChatUnreadCubit (مستقل تمامًا عن ChatCubit بتاع المحادثة)
/// عشان مفيش أي تعارض/فلاش في شاشة الشات.
///
/// لازم تلفها بـ ChatUnreadProvider (تحت) مرة واحدة على مستوى الشاشة
/// (Profile / Home) عشان الـ polling يفضل شغال.
class ChatUnreadBadgeIcon extends StatelessWidget {
  final double iconSize;
  final Color? color;
  final bool navigateOnTap;

  const ChatUnreadBadgeIcon({
    super.key,
    this.iconSize = 28,
    this.color,
    this.navigateOnTap = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: navigateOnTap
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatUsersScreen()),
              );
            }
          : null,
      child: BlocBuilder<ChatUnreadCubit, ChatState>(
        builder: (context, state) {
          int count = 0;
          if (state is UnreadCountUpdated) count = state.count;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.chat_bubble_outline_rounded,
                  fontWeight: FontWeight.w100, size: iconSize.sp, color: color),
              if (count > 0 && uId != null)
                Positioned(
                  top: -5.h,
                  right: -4.w,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD2B095),
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 15, minHeight: 15),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Provider جاهز تحطه فوق أي شاشة عايز البادج يظهر فيها (Profile / Home)
class ChatUnreadProvider extends StatelessWidget {
  final Widget child;
  const ChatUnreadProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = ChatUnreadCubit(ChatService(Dio()));
        if (uId != null) cubit.startPolling(uId!);
        return cubit;
      },
      child: child,
    );
  }
}
