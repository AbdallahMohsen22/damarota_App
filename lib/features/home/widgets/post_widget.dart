import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/report_on_posts/cuibt/report_on_post_cuibt.dart';
import '../../../core/shared_constants.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../../my_beep/cuibt/mention_cuibt.dart';
import '../../my_beep/cuibt/mention_state.dart';
import '../../post/model/post_model.dart';
import '../../search_by_username/cuibt.dart';

class ImageModel {
  final String? image;

  ImageModel(this.image);
}

class PostWidget extends StatelessWidget {
  final String imageUrl;
  final String carName;
  final Post? postsModel;

  PostWidget({
    super.key,
    required this.carName,
    required this.imageUrl,
    this.postsModel,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- صورة السيارة ---
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                height: 180.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => Icon(Icons.error_outline),
              ),
            ),

            // --- اسم السيارة ---
            Padding(
              padding: EdgeInsets.all(10.0.w),
              child: Text(
                carName,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0.w),
      child: Column(
        children: [],
      ),
    );
  }

 */
  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // return Dialog(
        //   backgroundColor: Colors.grey[700],
        //   shape: RoundedRectangleBorder(
        //     borderRadius: BorderRadius.circular(0),
        //   ),
        //   child: ClipRRect(
        //     borderRadius: BorderRadius.circular(0),
        //     child: Container(
        //       // height: 400,
        //       // width: 300,
        //       padding: EdgeInsets.all(0),
        //       child: Stack(
        //         children: <Widget>[
        //           ClipRRect(
        //             borderRadius: BorderRadius.circular(0),
        //             child: Image.network(imageUrl,fit: BoxFit.cover,),
        //           ),
        //
        //           SizedBox(height: 5.0),
        //           Positioned(
        //             right: -15,top: -17,
        //             child: IconButton(
        //                 onPressed: () {
        //                   Navigator.of(context).pop();
        //                 },
        //                 icon: Icon(Icons.close)
        //             ),
        //           )
        //         ],
        //       ),
        //     ),
        //   ),
        // );
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0.0),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(0.0),
            child: Container(
              child: OrientationBuilder(
                builder: (context, orientation) {
                  return Stack(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(0.0),
                        child: orientation == Orientation.portrait
                            ? CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              )
                            : SizedBox(
                                width: MediaQuery.of(context).size.width,
                                height: MediaQuery.of(context).size.height,
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.contain,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                      ),
                      if (orientation == Orientation.portrait)
                        const SizedBox(height: 16.0),
                      if (orientation == Orientation.portrait)
                        Positioned(
                          right: -15,
                          top: -17,
                          child: IconButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.close),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // static void show(BuildContext context, {required int postId, required String userId}) {
  //   // List of report options
  //   final List<String> reportOptions = [
  //     "Report ads fake info",
  //     "Report ads price",
  //     "Report seller not answer",
  //     "Report bad words",
  //     "Another Reports"
  //   ];
  //
  //   String? selectedReport;
  //
  //   showModalBottomSheet(
  //     context: context,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (BuildContext context) {
  //       return Padding(
  //         padding: const EdgeInsets.all(16.0),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text(
  //               "Report List",
  //               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //             ),
  //             const SizedBox(height: 8),
  //             Text(
  //               "Choose what you want to report to us",
  //               style: TextStyle(fontSize: 16, color: Colors.grey),
  //             ),
  //             const SizedBox(height: 16),
  //             Expanded(
  //               child: ListView.builder(
  //                 shrinkWrap: true,
  //                 itemCount: reportOptions.length,
  //                 itemBuilder: (context, index) {
  //                   return RadioListTile<String>(
  //                     title: Text(reportOptions[index]),
  //                     value: reportOptions[index],
  //                     groupValue: selectedReport,
  //                     onChanged: (value) {
  //                       selectedReport = value;
  //                       // Force UI rebuild
  //                       (context as Element).markNeedsBuild();
  //                     },
  //                   );
  //                 },
  //               ),
  //             ),
  //             ElevatedButton(
  //               onPressed: () {
  //                 if (selectedReport == null) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(content: Text("Please select a report option")),
  //                   );
  //                   return;
  //                 }
  //
  //                 // Call the Cubit to send the report
  //                 AddReportOnPostCubit.get(context).addReportOnPost(
  //                   title: selectedReport!,
  //                   postId: postId,
  //                   userId: userId,
  //                 );
  //
  //                 Navigator.pop(context); // Close the bottom sheet
  //               },
  //               child: Text("SEND"),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
}

class ReportBottomSheet {
  static void show(BuildContext context, {int? postId, String? userId}) {
    // List of report options
    final List<String> reportOptions = [
      "Report ads fake info",
      "Report ads price",
      "Report seller not answer",
      "Report bad words",
      "Another Reports",
    ];

    String? selectedReport;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Report List",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Choose what you want to report to us",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: reportOptions.length,
                  itemBuilder: (context, index) {
                    return RadioListTile<String>(
                      title: Text(reportOptions[index]),
                      value: reportOptions[index],
                      groupValue: selectedReport,
                      onChanged: (value) {
                        selectedReport = value;
                        // Force UI rebuild
                        (context as Element).markNeedsBuild();
                        log("selectedReport=== ${selectedReport}");
                      },
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (selectedReport == null ||
                      postId == null ||
                      userId == null) {
                    Constants.showToast(
                      msg: 'Please select a report option!',
                      gravity: ToastGravity.BOTTOM,
                      color: Colors.red,
                    );
                    return;
                  }
                  // Call the Cubit to send the report
                  AddReportOnPostCubit.get(context).addReportOnPost(
                    title: selectedReport!,
                    postId: postId,
                    userId: userId,
                  );

                  Navigator.pop(context); // Close the bottom sheet
                },
                child: Container(
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: Colors.grey,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Send", style: TextStyles.font20BlackBold(context)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class BeepBottomSheet {
  static void show(BuildContext context, {int? postId, String? userId}) {
    final TextEditingController _searchController = TextEditingController();
    String? userMentionId;
    final ValueNotifier<int?> selectedIndexNotifier = ValueNotifier<int?>(
      null,
    ); // Notifier for selected index

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                "Beep List",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Choose your friend you want beep",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 35.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(FontAwesomeIcons.at),
                      horizontalSpace(5),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey, // Gray background color
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(
                                  0.2,
                                ), // Shadow color
                                offset: Offset(3, 3), // Position of shadow
                                blurRadius: 5, // Blurriness of the shadow
                              ),
                            ],
                          ),
                          child: AppTextFormField(
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: () {
                                final userName = _searchController.text;
                                if (userName.isNotEmpty) {
                                  context.read<SearchCubit>().searchUsers(
                                    userName,
                                  );
                                }
                              },
                            ),
                            backgroundColor: Colors.grey,
                            controller: _searchController,
                            hintText: 'Type your friend name',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid user name ';
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: BlocConsumer<SearchCubit, SearchState>(
                  listener: (context, state) {
                    if (state is SearchError) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.error)));
                    }
                  },
                  builder: (context, state) {
                    if (state is SearchLoading) {
                      return Center(child: CupertinoActivityIndicator());
                    } else if (state is SearchSuccess) {
                      if (state.users.isEmpty) {
                        return Center(child: Text("No users found."));
                      }

                      return ValueListenableBuilder<int?>(
                        valueListenable: selectedIndexNotifier,
                        builder: (context, selectedIndex, child) {
                          return ListView.builder(
                            itemCount: state.users.length,
                            itemBuilder: (context, index) {
                              final user = state.users[index];
                              final isSelected = selectedIndex == index;

                              return InkWell(
                                onTap: () {
                                  userMentionId = user.id;
                                  selectedIndexNotifier.value =
                                      index; // Update notifier
                                  log("userMentionId==${userMentionId}");
                                },
                                child: Container(
                                  color: isSelected
                                      ? Colors.blue.withOpacity(0.2)
                                      : Colors.transparent,
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundImage: NetworkImage(
                                        "${ApiConstants.imageApi}${user.imageLogo}",
                                      ),
                                    ),
                                    title: Text(
                                      "${user.firstName} ${user.lastName}",
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    } else {
                      return Center(child: Text("Search for users."));
                    }
                  },
                ),
              ),
              BlocConsumer<MentionCubit, MentionState>(
                listener: (context, state) {
                  if (state is MentionSuccess) {
                    Constants.showToast(
                      msg: state.message!,
                      gravity: ToastGravity.BOTTOM,
                      color: Colors.green,
                    );
                    Navigator.of(context).pop();
                  } else if (state is MentionError) {
                    Constants.showToast(
                      msg: "Mention failed",
                      gravity: ToastGravity.BOTTOM,
                      color: Colors.green,
                    );
                  }
                },
                builder: (context, state) {
                  if (state is MentionLoading) {
                    return const CupertinoActivityIndicator();
                  }

                  return ElevatedButton(
                    onPressed: () {
                      final description = "Mention";
                      if (postId != null || userId != null) {
                        // Create the request object and send it
                        final mentionRequest = MentionRequest(
                          description: description,
                          userOwnerMentionId: userId!,
                          userMentionId: userMentionId!,
                          postId: postId!,
                        );
                        context.read<MentionCubit>().sendMention(
                          mentionRequest,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Description cannot be empty!"),
                          ),
                        );
                      }
                    },
                    child: Container(
                      height: 30,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: Colors.grey,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Send",
                            style: TextStyles.font20BlackBold(context),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
