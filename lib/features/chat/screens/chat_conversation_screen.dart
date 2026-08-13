import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../../core/theming/colors.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/widgets/reusableborderedimage.dart';
import '../../visitor_profile/VisitedFolloweScreen.dart';
import '../../visitor_profile/VisitedProfileScreen.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_states.dart';
import '../models/chat_models.dart';
import '../services/chat_service.dart';

class ChatConversationScreen extends StatefulWidget {
  final ChatUser targetUser;
  const ChatConversationScreen({super.key, required this.targetUser});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  late final ChatCubit _cubit;
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _cubit = ChatCubit(ChatService(Dio()));
    if (uId != null) {
      _cubit.openConversation(
        currentUserId: uId!,
        targetUserId: widget.targetUser.id,
      );
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _cubit.close();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _cubit.sendText(text);
    _msgCtrl.clear();
    _scrollToBottom();
  }

  // ✅ الفويس بقت حقيقية - بتاخد المسار من _VoiceRecorderButton وترفعه
  // على /api/Chat/voice عن طريق الكيوبت.
  void _onVoiceRecorded(String filePath) {
    _cubit.sendVoice(filePath);
    _scrollToBottom();
  }

  // ────────────────────────────────────────────────────────────
  // 💤 مشاركة الموقع - متعملة comment مؤقتًا بناءً على طلبك،
  // لأن كل إعلان أصلاً فيه لوكيشن البائع. لو احتجتها تاني في
  // المستقبل، فك الكومنت هنا وفي _Composer تحت وفي chat_cubit.dart
  // وفي chat_service.dart.
  // ────────────────────────────────────────────────────────────
  // Future<void> _shareLocationPlaceholder() async {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(content: Text(S.of(context).locationFeaturePending)),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: InkWell(
            onTap: () {
              final type = (widget.targetUser.usersType ?? '').toLowerCase();
              final isFollowerType = type == 'user' || type == 'follower';
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => isFollowerType
                      ? VisitedFollowerScreen(
                          visitorId: uId!,
                          profileUserId: widget.targetUser.id,
                        )
                      : VisitedProfileScreen(
                          visitorId: uId!,
                          profileUserId: widget.targetUser.id,
                        ),
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ReusableBorderedImage(
                  imageUrl:
                      (widget.targetUser.profilePicture != null &&
                          widget.targetUser.profilePicture!.isNotEmpty)
                      ? "${ApiConstants.imageApi}${widget.targetUser.profilePicture}"
                      : '',
                  size: 36,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    widget.targetUser.userName,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocConsumer<ChatCubit, ChatState>(
                listener: (context, state) {
                  if (state is ConversationLoaded) _scrollToBottom();
                },
                builder: (context, state) {
                  if (state is ConversationLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ConversationError) {
                    return Center(
                      child: Text(
                        '${S.of(context).failedToLoadMessages}: ${state.message}',
                      ),
                    );
                  }
                  final messages = state is ConversationLoaded
                      ? state.messages
                      : <ChatMessage>[];
                  if (messages.isEmpty) {
                    return Center(
                      child: Text(S.of(context).startConversationNow),
                    );
                  }
                  return ListView.builder(
                    controller: _scrollCtrl,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 8.h,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final m = messages[index];
                      final isMe = m.senderId == uId;
                      return _MessageBubble(message: m, isMe: isMe);
                    },
                  );
                },
              ),
            ),
            _Composer(
              controller: _msgCtrl,
              onSend: _send,
              onVoiceRecorded: _onVoiceRecorded,
              // onLocation: _shareLocationPlaceholder, // 💤 متعلقة comment
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  const _MessageBubble({required this.message, required this.isMe});

  void _showDeleteConfirm(BuildContext context) {
    Constants.showConfirmDialog(
      context: context,
      title: S.of(context).deleteMessageTitle,
      content: S.of(context).deleteMessageConfirm,
      onConfirm: () {
        Navigator.pop(context); // يقفل الديالوج
        context.read<ChatCubit>().deleteMessage(message.id);
      },
    );
  }

  Widget _statusIcon(BuildContext context) {
    // مؤقتًا: delivered = read (لحد ما يتضاف endpoint حقيقي للـ delivered)
    IconData icon;
    Color color;
    if (message.isRead) {
      icon = Icons.done_all_rounded;
      color = Colors.white70;
    } else if (message.isDelivered) {
      icon = Icons.done_all_rounded;
      color = Colors.white70;
    } else {
      icon = Icons.done_rounded;
      color = Colors.white70;
    }
    return Icon(icon, size: 14, color: color);
  }

  Widget _content(BuildContext context) {
    switch (message.type) {
      case ChatMessageType.voice:
        if (message.voiceUrl == null || message.voiceUrl!.isEmpty) {
          return Text(
            S.of(context).voiceMessage,
            style: TextStyle(
              color: isMe ? Colors.white : null,
              fontSize: 12.sp,
            ),
          );
        }
        return _VoiceMessagePlayer(url: message.voiceUrl!, isMe: isMe);

      // 💤 مشاركة الموقع - متعملة comment (شوف الشرح فوق في الملف)
      // case ChatMessageType.location:
      //   return Row(
      //     mainAxisSize: MainAxisSize.min,
      //     children: [
      //       Icon(Icons.location_on_rounded,
      //           color: isMe ? Colors.white : ColorsManager.deepGold(context)),
      //       SizedBox(width: 6.w),
      //       Text(
      //         message.locationLabel ?? S.of(context).locationShared,
      //         style: TextStyle(
      //             color: isMe ? Colors.white : null, fontSize: 12.sp),
      //       ),
      //     ],
      //   );

      case ChatMessageType.location:
      case ChatMessageType.image:
      case ChatMessageType.text:
        return Text(
          message.content,
          style: TextStyle(color: isMe ? Colors.white : null, fontSize: 13.sp),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showDeleteConfirm(context),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72,
          ),
          decoration: BoxDecoration(
            gradient: isMe ? GradientsManager.mainGoldGradient(context) : null,
            color: isMe
                ? null
                : ColorsManager.gray(context).withValues(alpha: 0.15),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isMe ? 14 : 2),
              bottomRight: Radius.circular(isMe ? 2 : 14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              _content(context),
              SizedBox(height: 2.h),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('hh:mm a').format(message.timestamp),
                    style: TextStyle(
                      fontSize: 9.sp,
                      color: isMe
                          ? Colors.white70
                          : ColorsManager.gray(context),
                    ),
                  ),
                  if (isMe) ...[SizedBox(width: 4.w), _statusIcon(context)],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// ✅ مشغّل الرسائل الصوتية - بيشغل/يوقف الملف من الـ URL المرجّع من
// /api/Chat/voice (اللي معمول له resolve في ChatMessage.fromJson).
// ════════════════════════════════════════════════════════════════
class _VoiceMessagePlayer extends StatefulWidget {
  final String url;
  final bool isMe;
  const _VoiceMessagePlayer({required this.url, required this.isMe});

  @override
  State<_VoiceMessagePlayer> createState() => _VoiceMessagePlayerState();
}

class _VoiceMessagePlayerState extends State<_VoiceMessagePlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<Duration>? _durSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<void>? _completeSub;

  @override
  void initState() {
    super.initState();
    _durSub = _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _posSub = _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
  }

  Future<void> _toggle() async {
    try {
      if (_isPlaying) {
        await _player.pause();
        setState(() => _isPlaying = false);
      } else {
        await _player.play(UrlSource(widget.url));
        setState(() => _isPlaying = true);
      }
    } catch (_) {
      // تشغيل فشل (مشكلة شبكة أو رابط)، نسيبه كما هو من غير كراش
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _durSub?.cancel();
    _posSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isMe ? Colors.white : ColorsManager.deepGold(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _toggle,
          child: Icon(
            _isPlaying
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_fill_rounded,
            color: color,
            size: 28,
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          _duration.inMilliseconds > 0
              ? '${_fmt(_position)} / ${_fmt(_duration)}'
              : S.of(context).voiceMessage,
          style: TextStyle(
            color: widget.isMe ? Colors.white : null,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// ✅ زرار تسجيل الصوت - Tap يبدأ التسجيل، Tap تاني يوقفه ويبعته.
// ════════════════════════════════════════════════════════════════
class _VoiceRecorderButton extends StatefulWidget {
  final void Function(String filePath) onRecorded;
  const _VoiceRecorderButton({required this.onRecorded});

  @override
  State<_VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<_VoiceRecorderButton> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  int _seconds = 0;
  Timer? _timer;
  String? _path;

  Future<void> _start() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S.of(context).microphonePermissionRequired)),
          );
        }
        return;
      }

      final dir = await getTemporaryDirectory();
      _path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: _path!,
      );

      setState(() {
        _isRecording = true;
        _seconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${S.of(context).voiceFeaturePending}: $e')),
        );
      }
    }
  }

  Future<void> _stop() async {
    _timer?.cancel();
    try {
      final path = await _recorder.stop();
      setState(() => _isRecording = false);
      if (path != null) {
        widget.onRecorded(path);
      }
    } catch (_) {
      setState(() => _isRecording = false);
    }
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    try {
      await _recorder.stop();
    } catch (_) {}
    setState(() => _isRecording = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  String _fmt(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (_isRecording) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.red),
            onPressed: _cancel,
          ),
          Icon(
            Icons.fiber_manual_record_rounded,
            color: Colors.red,
            size: 12.sp,
          ),
          SizedBox(width: 4.w),
          Text(
            _fmt(_seconds),
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorsManager.deepGold(context),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.send_rounded,
              color: ColorsManager.deepGold(context),
            ),
            onPressed: _stop,
          ),
        ],
      );
    }
    return IconButton(
      icon: Icon(
        Icons.mic_none_rounded,
        color: ColorsManager.deepGold(context),
      ),
      onPressed: _start,
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final void Function(String filePath) onVoiceRecorded;
  // final VoidCallback? onLocation; // 💤 متعلقة comment

  const _Composer({
    required this.controller,
    required this.onSend,
    required this.onVoiceRecorded,
    // this.onLocation,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        child: Row(
          children: [
            // ────────────────────────────────────────────────────
            // 💤 زرار مشاركة الموقع - متعمل comment بناءً على طلبك
            // (اللوكيشن مش مهمة لإن كل إعلان أصلاً فيه لوكيشن البائع).
            // لو احتجته تاني، فك الكومنت هنا وف الأماكن التانية
            // المذكورة فوق في الملف.
            // ────────────────────────────────────────────────────
            // IconButton(
            //   icon: Icon(Icons.location_on_outlined,
            //       color: ColorsManager.deepGold(context)),
            //   onPressed: onLocation,
            // ),
            _VoiceRecorderButton(onRecorded: onVoiceRecorded),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: S.of(context).typeMessage,
                  filled: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(width: 6.w),
            InkWell(
              onTap: onSend,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: GradientsManager.mainGoldGradient(context),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
