import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/routing/routes.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/gradientscolor.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../../core/widgets/reusableborderedimage.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_states.dart';
import '../models/chat_models.dart';
import '../services/chat_service.dart';
import 'chat_conversation_screen.dart';

class ChatUsersScreen extends StatefulWidget {
  const ChatUsersScreen({super.key});

  @override
  State<ChatUsersScreen> createState() => _ChatUsersScreenState();
}

class _ChatUsersScreenState extends State<ChatUsersScreen> {
  late final ChatCubit _cubit;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = ChatCubit(ChatService(Dio()));
    if (uId != null) {
      _cubit.loadUsers(uId!);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).chatTitle),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (q) => _cubit.searchUsers(uId ?? '', q),
                decoration: InputDecoration(
                  hintText: S.of(context).searchForUser,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  if (state is ChatUsersLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ChatUsersError) {
                    return Center(
                      child: Text(
                        '${S.of(context).failedToLoadChats}: ${state.message}',
                      ),
                    );
                  }
                  if (state is ChatUsersLoaded) {
                    if (state.users.isEmpty) {
                      return Center(
                        child: Text(S.of(context).noConversationsYet),
                      );
                    }
                    return ListView.separated(
                      itemCount: state.users.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: ColorsManager.gray(
                          context,
                        ).withValues(alpha: 0.2),
                      ),
                      itemBuilder: (context, index) {
                        final u = state.users[index];
                        return _UserTile(user: u);
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final ChatUser user;
  const _UserTile({required this.user});

  void _goToProfile(BuildContext context) {
    goToUserProfile(context, profileUserId: user.id, usersType: user.usersType);
  }

  String _displayName() {
    final en = "${user.firstName ?? ''} ${user.lastName ?? ''}".trim();
    final ar = "${user.firstNameArabic ?? ''} ${user.lastNameArabic ?? ''}"
        .trim();
    if (en.isEmpty && ar.isEmpty) return user.userName;
    if (en.isEmpty) return ar;
    if (ar.isEmpty) return en;
    return "$en - $ar";
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: GestureDetector(
        // onTap: () => _goToProfile(context),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatConversationScreen(targetUser: user),
            ),
          );
        },
        child: Stack(
          children: [
            ReusableBorderedImage(
              imageUrl:
                  (user.profilePicture != null &&
                      user.profilePicture!.isNotEmpty)
                  ? "${ApiConstants.imageApi}${user.profilePicture}"
                  : '',
              size: 48,
            ),
            if (user.isOnline)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      title: GestureDetector(
        // onTap: () => _goToProfile(context),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatConversationScreen(targetUser: user),
            ),
          );
        },
        child: Text(
          _displayName(),
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
        ),
      ),
      trailing: Container(
        decoration: BoxDecoration(
          gradient: GradientsManager.mainGoldGradient(context),
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(6),
        child: const Icon(
          Icons.chat_bubble_outline_rounded,
          size: 16,
          color: Colors.white,
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatConversationScreen(targetUser: user),
          ),
        );
      },
    );
  }
}
