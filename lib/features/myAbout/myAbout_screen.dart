import 'package:damarota_new/core/shared_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theming/colors.dart';
import 'cubit/about_cubit.dart';
import 'cubit/about_state.dart';
import 'package:damarota_new/generated/l10n.dart';

class MyAboutScreen extends StatefulWidget {
  final bool isvisitor;
  final String? visitorId;
  final String profileUserId;
  final String initialAbout;
  final Map<String, String> initialSocialLinks;

  const MyAboutScreen({
    super.key,
    this.isvisitor = false,
    required this.profileUserId,
    this.visitorId,
    this.initialAbout = '',
    this.initialSocialLinks = const {},
  });

  @override
  State<MyAboutScreen> createState() => _MyAboutScreenState();
}

class _MyAboutScreenState extends State<MyAboutScreen> {
  late TextEditingController _aboutController;
  bool _isEditingAbout = false;
  bool _isEditingSocialLinks = false;

  late String _about;
  late Map<String, String> _socialLinks;

  List<Map<String, TextEditingController>> _linkControllers = [];

  static const _gradient = LinearGradient(
    colors: [Color(0xFFD2B095), Color(0xFFB49076), Color(0xFFA67F62)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _about = widget.initialAbout;
    // Deep copy so mutations don't affect the original map
    _socialLinks = Map<String, String>.from(widget.initialSocialLinks);
    _aboutController = TextEditingController(text: _about);
  }

  @override
  void dispose() {
    _aboutController.dispose();
    _disposeLinkControllers();
    super.dispose();
  }

  void _disposeLinkControllers() {
    for (final c in _linkControllers) {
      c['platform']!.dispose();
      c['url']!.dispose();
    }
    _linkControllers = [];
  }

  void _initLinkControllers() {
    _disposeLinkControllers();
    if (_socialLinks.isEmpty) {
      _linkControllers = [
        {
          'platform': TextEditingController(),
          'url': TextEditingController(),
        }
      ];
    } else {
      _linkControllers = _socialLinks.entries
          .map((e) => {
                'platform': TextEditingController(text: e.key),
                'url': TextEditingController(text: e.value),
              })
          .toList();
    }
  }

  void _addLinkRow() {
    setState(() {
      _linkControllers.add({
        'platform': TextEditingController(),
        'url': TextEditingController(),
      });
    });
  }

  void _removeLinkRow(int index) {
    if (_linkControllers.length <= 1) return;
    setState(() {
      _linkControllers[index]['platform']!.dispose();
      _linkControllers[index]['url']!.dispose();
      _linkControllers.removeAt(index);
    });
  }

  Map<String, String>? _collectLinks() {
    final result = <String, String>{};
    for (final c in _linkControllers) {
      final platform = c['platform']!.text.trim();
      final url = c['url']!.text.trim();
      if (platform.isEmpty || url.isEmpty) {
        Constants.showToast(msg: S.of(context).pleaseFillAllFields);
        return null;
      }
      result[platform] = url;
    }
    if (result.isEmpty) {
      Constants.showToast(msg: S.of(context).addAtLeastOneLink);
      return null;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AboutCubit(),
      child: BlocConsumer<AboutCubit, AboutState>(
        listener: (context, state) {
          if (state is AboutUpdateSuccess) {
            Constants.showToast(msg: S.of(context).updatedSuccessfully);
            setState(() {
              _about = state.updatedAbout;
              _aboutController.text = _about;
              _isEditingAbout = false;
            });
          } else if (state is SocialLinksUpdateSuccess) {
            Constants.showToast(msg: S.of(context).updatedSuccessfully);
            setState(() => _isEditingSocialLinks = false);
          } else if (state is AboutError) {
            Constants.showToast(msg: state.message);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Loading bar
                if (state is AboutLoading)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor:
                          ColorsManager.softGold(context).withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFB49076)),
                    ),
                  ),

                // ── About card ──────────────────────────────
                _buildCard(
                  child: _isEditingAbout
                      ? _buildEditAboutMode(context)
                      : _buildViewAboutMode(context),
                ),

                SizedBox(height: 16.h),

                // ── Social Links card ───────────────────────
                _buildCard(
                  child: _isEditingSocialLinks
                      ? _buildEditSocialLinksMode(context)
                      : _buildViewSocialLinksMode(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFD2B095).withOpacity(0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA67F62).withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // ── About: View ────────────────────────────────────────────────
  Widget _buildViewAboutMode(BuildContext context) {
    final isEmpty = _about.isEmpty;
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(S.of(context).aboutMe),
          SizedBox(height: 12.h),
          _divider(),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: const Color(0xFFD2B095).withOpacity(0.4),
              ),
            ),
            child: Text(
              isEmpty ? S.of(context).noAboutTextProvided : _about,
              style: TextStyle(
                fontSize: 14.sp,
                color: isEmpty
                    ? ColorsManager.secondaryText(context)
                    : Theme.of(context).textTheme.bodyMedium?.color,
                height: 1.65,
                fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
          if (!widget.isvisitor) ...[
            SizedBox(height: 16.h),
            Center(
              child: _gradientButton(
                label: S.of(context).editAbout,
                icon: Icons.edit_note_rounded,
                onTap: () => setState(() => _isEditingAbout = true),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── About: Edit ────────────────────────────────────────────────
  // Fix: compact field (minLines/maxLines), always-visible border
  Widget _buildEditAboutMode(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _sectionHeader(S.of(context).editAbout),
          SizedBox(height: 12.h),
          TextFormField(
            controller: _aboutController,
            minLines: 3,
            maxLines: 5,
            style: TextStyle(
              fontSize: 14.sp,
              color: Theme.of(context).textTheme.bodyMedium?.color,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: S.of(context).writeSomethingAboutYourself,
              hintStyle: TextStyle(
                fontSize: 13.sp,
                color: ColorsManager.secondaryText(context),
                fontStyle: FontStyle.italic,
              ),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              // Always visible border
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(
                  color: const Color(0xFFD2B095).withOpacity(0.6),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: BorderSide(
                  color: const Color(0xFFD2B095).withOpacity(0.6),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
                borderSide: const BorderSide(
                  color: Color(0xFFB49076),
                  width: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          _actionButtons(
            context: context,
            onConfirm: () {
              final text = _aboutController.text.trim();
              if (text.isNotEmpty) {
                context.read<AboutCubit>().updateAbout(
                      userId: widget.profileUserId,
                      newAbout: text,
                      currentSocialLinks: _socialLinks,
                    );
              } else {
                Constants.showToast(msg: S.of(context).aboutCannotBeEmpty);
              }
            },
            onCancel: () => setState(() {
              _aboutController.text = _about;
              _isEditingAbout = false;
            }),
          ),
        ],
      ),
    );
  }

  // ── Social Links: View ─────────────────────────────────────────
  Widget _buildViewSocialLinksMode(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(S.of(context).socialLinks),
          SizedBox(height: 12.h),
          _divider(),
          SizedBox(height: 14.h),

          // Fix: show links if _socialLinks is populated from initialSocialLinks
          if (_socialLinks.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: const Color(0xFFD2B095).withOpacity(0.4),
                ),
              ),
              child: Text(
                S.of(context).noSocialLinksProvided,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ColorsManager.secondaryText(context),
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ..._socialLinks.entries.map((e) => _linkTile(e.key, e.value)),

          if (!widget.isvisitor) ...[
            SizedBox(height: 16.h),
            Center(
              child: _gradientButton(
                label: S.of(context).editSocialLinks,
                icon: Icons.link_rounded,
                onTap: () => setState(() {
                  _initLinkControllers();
                  _isEditingSocialLinks = true;
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _linkTile(String platform, String url) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: const Color(0xFFD2B095).withOpacity(0.4),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.link_rounded, size: 16, color: Color(0xFFB49076)),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    platform,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    url,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFFB49076),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Social Links: Edit ─────────────────────────────────────────
  Widget _buildEditSocialLinksMode(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _sectionHeader(S.of(context).editSocialLinks),
          SizedBox(height: 12.h),

          ..._linkControllers.asMap().entries.map((entry) {
            final i = entry.key;
            final c = entry.value;
            return Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Platform Name field
                  TextFormField(
                    controller: c['platform'],
                    style: TextStyle(fontSize: 13.sp),
                    decoration: _fieldDecoration(
                      S.of(context).platformName, // renamed
                      context,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  // URL field + remove button
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: c['url'],
                          style: TextStyle(fontSize: 13.sp),
                          decoration: _fieldDecoration(
                            S.of(context).link,
                            context,
                          ),
                        ),
                      ),
                      if (_linkControllers.length > 1) ...[
                        SizedBox(width: 6.w),
                        InkWell(
                          onTap: () => _removeLinkRow(i),
                          borderRadius: BorderRadius.circular(8.r),
                          child: Padding(
                            padding: EdgeInsets.all(6.w),
                            child: Icon(
                              Icons.remove_circle_outline,
                              size: 20,
                              color: ColorsManager.secondaryText(context),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 6.h),
                  // Subtle separator between link rows
                  if (i < _linkControllers.length - 1)
                    Divider(
                      color: const Color(0xFFD2B095).withOpacity(0.3),
                      height: 1,
                    ),
                ],
              ),
            );
          }),

          // Add another link
          InkWell(
            onTap: _addLinkRow,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFB49076).withOpacity(0.5),
                ),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_circle_outline,
                      size: 16, color: Color(0xFFB49076)),
                  SizedBox(width: 6.w),
                  Text(
                    S.of(context).addLink,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: const Color(0xFFB49076),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 14.h),
          _actionButtons(
            context: context,
            onConfirm: () {
              final links = _collectLinks();
              if (links != null) {
                setState(() => _socialLinks = links);
                context.read<AboutCubit>().updateSocialLinks(
                      userId: widget.profileUserId,
                      socialLinks: links,
                      currentAbout: _about,
                    );
              }
            },
            onCancel: () => setState(() => _isEditingSocialLinks = false),
          ),
        ],
      ),
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────
  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18.h,
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontFamily: 'Jannah',
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFD2B095).withOpacity(0.6),
            const Color(0xFFA67F62).withOpacity(0.2),
            Colors.transparent,
          ],
        ),
      ),
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: _gradient,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA67F62).withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.black),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: 'Jannah',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons({
    required BuildContext context,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
  }) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onConfirm,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 11.h),
              decoration: BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFA67F62).withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline_rounded,
                      size: 16, color: Colors.black),
                  SizedBox(width: 6.w),
                  Text(
                    S.of(context).confirm,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      fontFamily: 'Jannah',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: InkWell(
            onTap: onCancel,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 11.h),
              decoration: BoxDecoration(
                color: ColorsManager.sofltGoldGrey(context),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: const Color(0xFFD2B095).withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cancel_outlined,
                    size: 16,
                    color: ColorsManager.secondaryText(context),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    S.of(context).cancel,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: ColorsManager.secondaryText(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(String hint, BuildContext context) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13.sp,
        color: ColorsManager.secondaryText(context),
        fontStyle: FontStyle.italic,
      ),
      filled: true,
      fillColor: Theme.of(context).scaffoldBackgroundColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      // Always visible border — same color whether focused or not
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: const Color(0xFFD2B095).withOpacity(0.6),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: BorderSide(
          color: const Color(0xFFD2B095).withOpacity(0.6),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(
          color: Color(0xFFB49076),
          width: 1.5,
        ),
      ),
    );
  }
}
