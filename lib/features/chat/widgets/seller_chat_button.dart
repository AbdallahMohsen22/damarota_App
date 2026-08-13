import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../home/show_need_login_sheet.dart';
import '../models/chat_models.dart';
import '../screens/chat_conversation_screen.dart';

/// زرار "راسل البائع" - يتحط في PostHeader أو PostIcons جنب زرار الاتصال/واتساب
/// الاستخدام:
///   SellerChatButton(
///     sellerId: postModel.user!.id!,
///     sellerName: postModel.user!.userName ?? '',
///     sellerImage: postModel.user!.imageLogo,
///   )
class SellerChatButton extends StatelessWidget {
  final String sellerId;
  final String sellerName;
  final String? sellerImage;
  final double size;

  const SellerChatButton({
    super.key,
    required this.sellerId,
    required this.sellerName,
    this.sellerImage,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        if (uId == null) {
          showNeedLoginSheet(context);
          return;
        }
        if (uId == sellerId) {
          // مينفعش تراسل نفسك (إعلانك انت)
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatConversationScreen(
              targetUser: ChatUser(
                id: sellerId,
                userName: sellerName,
                email: '',
                isOnline: false,
                profilePicture: sellerImage,
              ),
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Icon(
          Icons.chat_bubble_outline_rounded,
          size: size.sp,
          color: ColorsManager.darkBlue(context),
        ),
      ),
    );
  }
}
