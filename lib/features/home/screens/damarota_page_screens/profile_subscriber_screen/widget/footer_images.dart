import 'dart:developer';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/pick_image_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../../core/helpers/spacing.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../../generated/l10n.dart';
import '../../profile_follower_screen/get_profile_data/model/profile_model.dart';
import '../cubit/update_sub_cubit.dart';
import '../sub_contract/cubit/agreements_cubit.dart';
import '../sub_contract/enum/agreement_enum.dart';
import '../sub_contract/screens/sub_contract_screen.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class FooterUpdateBasicsImages extends StatefulWidget {
  final UserProfile? userProfile;

  const FooterUpdateBasicsImages({super.key, this.userProfile});

  @override
  State<FooterUpdateBasicsImages> createState() =>
      _FooterUpdateBasicsImagesState();
}

class _FooterUpdateBasicsImagesState extends State<FooterUpdateBasicsImages> {
  bool isContractRemoved = false;
  bool isReceiptRemoved = false;

  bool _canEnterStep(SubscriptionStepStatus? status) {
    return status == null || status == SubscriptionStepStatus.NotStarted;
  }

  final GlobalKey _receiptPreviewKey = GlobalKey();

  Future<void> shareReceiptPreviewAsPdf() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      final boundary =
          _receiptPreviewKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        Constants.showToast(msg: S.of(context).receiptPreviewNotReady);
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        Constants.showToast(msg: S.of(context).failedToCaptureReceipt);
        return;
      }

      final Uint8List imageBytes = byteData.buffer.asUint8List();

      final pdf = pw.Document();
      final memoryImage = pw.MemoryImage(imageBytes);

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Image(memoryImage, fit: pw.BoxFit.contain),
            );
          },
        ),
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/receipt_preview.pdf');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles([
        XFile(file.path),
      ], text: S.of(context).receiptPdfShareText);
    } catch (e) {
      Constants.showToast(msg: S.of(context).failedToShareReceiptPdf);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateSubCubit, UpdateSubState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        var cubit = UpdateSubCubit.get(context);
        print("imageContract=====>>> ${widget.userProfile?.imageContract}");
        print("imageReceipt=====>>> ${widget.userProfile?.imageReceipt}");
        print("${ApiConstants.imageApi}${widget.userProfile?.imageContract}");
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Spacer(),

            (widget.userProfile?.imageContract != null && !isContractRemoved)
                ? _buildProfileImageWidget(
                    imageUrl:
                        "https://drive.google.com/uc?export=view&id=1wGzBruP6Mwm1CM-c7H4REdeAoDkxsqAQ",
                    title: S.of(context).footerContract,
                    statusNote:
                        widget.userProfile?.contractStatus ==
                            SubscriptionStepStatus.UserSubmitted
                        ? S.of(context).footerWaitingApproval
                        : null,
                    onRemove: () {},
                    onContractTap: () {
                      if (!(widget.userProfile?.contractStatus ==
                          SubscriptionStepStatus.UserSubmitted))
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) =>
                                  AgreementsCubit(dio: Dio())
                                    ..fetchAgreementsStatus(uId!),
                              child: SubscriberContractScreen(
                                fullName: widget.userProfile?.firstName != null
                                    ? '${widget.userProfile?.firstName} ${widget.userProfile?.lastName}'
                                    : '',
                              ),
                            ),
                          ),
                        );
                      else
                        // ✅ FIX: previously silent — now matches Receipt's behavior.
                        Constants.showErrorDialog(
                          context: context,
                          msg: S.of(context).footerCannotModifyContract,
                        );
                    },
                    onPick: getGallerycontractImage,
                    onTitleTap: () {
                      final contractStatus = widget.userProfile?.contractStatus;
                      if (_canEnterStep(contractStatus) &&
                          (!(widget.userProfile?.contractStatus ==
                              SubscriptionStepStatus.UserSubmitted))) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider(
                              create: (_) =>
                                  AgreementsCubit(dio: Dio())
                                    ..fetchAgreementsStatus(uId!),
                              child: SubscriberContractScreen(
                                fullName: widget.userProfile?.firstName != null
                                    ? '${widget.userProfile?.firstName} ${widget.userProfile?.lastName}'
                                    : '',
                              ),
                            ),
                          ),
                        );
                      } else {
                        if (!(widget.userProfile?.contractStatus ==
                            SubscriptionStepStatus.UserSubmitted))
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                create: (_) =>
                                    AgreementsCubit(dio: Dio())
                                      ..fetchAgreementsStatus(uId!),
                                child: SubscriberContractScreen(
                                  isContract: _canEnterStep(contractStatus),
                                  fullName:
                                      widget.userProfile?.firstName != null
                                      ? '${widget.userProfile?.firstName} ${widget.userProfile?.lastName}'
                                      : '',
                                ),
                              ),
                            ),
                          );
                        else
                          // ✅ FIX: previously silent — now matches Receipt's behavior.
                          Constants.showErrorDialog(
                            context: context,
                            msg: S.of(context).footerCannotModifyContract,
                          );
                      }
                    },
                    context: context,
                  )
                : PickImage(
                    title: S.of(context).footerContract,
                    imageFile: cubit.ImageContract,
                    getGalleryImage: getGallerycontractImage,
                    removeImage: removecontractImage,
                  ),

            const Spacer(),
            // Receipt Photo
            (widget.userProfile?.imageReceipt != null && !isReceiptRemoved)
                ? _buildProfileImageWidgetReceipt(
                    imageUrl: "assets/receipt_img.png",
                    isasset: true,
                    title:
                        ((widget.userProfile?.imageReceipt == 'No Image' ||
                            widget.userProfile!.imageReceipt!.contains(
                              'No Image',
                            )))
                        ? S.of(context).footerReceipt + " (not Activated)"
                        : S.of(context).footerReceipt,
                    statusNote:
                        widget.userProfile?.receiptStatus ==
                            SubscriptionStepStatus.UserSubmitted
                        ? S.of(context).footerWaitingApproval
                        : null,
                    onRemove: () {},
                    onPick: getGalleryreceiptImage,
                    onTitleTap: () {
                      final receiptStatus = widget.userProfile?.receiptStatus;

                      Constants.showErrorDialog(
                        context: context,
                        msg: S.of(context).footerCannotModifyReceipt,
                      );
                    },
                    context: context,
                  )
                : PickImage(
                    title: S.of(context).footerReceipt,
                    imageFile: cubit.ImageReceipt,
                    getGalleryImage: getGalleryreceiptImage,
                    removeImage: removereceiptImage,
                  ),

            const Spacer(),
          ],
        );
      },
    );
  }

  ///contract
  final ImagePicker picker = ImagePicker();

  String contractImageUrl = '';
  XFile? contractImage;
  File? contractImageFile;

  Future<void> getGallerycontractImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUploadRctandcont(subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadContract,
      );
      return;
    }
    contractImage = await picker.pickImage(source: ImageSource.gallery);
    if (contractImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        UpdateSubCubit.get(context).ImageContract = File(contractImage!.path);
        UpdateSubCubit.get(context).isImageContractModified = true;
        print(UpdateSubCubit.get(context).ImageContract!.path);
      });
    } else {}
  }

  void removecontractImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      UpdateSubCubit.get(context).ImageContract = null;
      UpdateSubCubit.get(context).isImageContractModified = true;
    });
  }

  ///receipt
  String receiptImageUrl = '';
  XFile? receiptImage;
  File? receiptImageFile;

  Future<void> getGalleryreceiptImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUploadRctandcont(subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadReceipt,
      );
      return;
    }
    receiptImage = await picker.pickImage(source: ImageSource.gallery);
    if (receiptImage != null) {
      setState(() {
        // context.read<RegisterCubit>().imageLicense = File(idImage!.path);
        UpdateSubCubit.get(context).ImageReceipt = File(receiptImage!.path);
        UpdateSubCubit.get(context).isImageReceiptModified = true;
        print(UpdateSubCubit.get(context).ImageReceipt!.path);
      });
    } else {}
  }

  void removereceiptImage() {
    setState(() {
      // context.read<RegisterCubit>().imageLicense = null;
      UpdateSubCubit.get(context).isImageReceiptModified = true;
      UpdateSubCubit.get(context).ImageReceipt = null;
    });
  }

  Widget _buildProfileImageWidgetReceipt({
    required String imageUrl,
    bool isasset = false,
    required String title,
    String? statusNote,
    required VoidCallback onRemove,
    required VoidCallback onPick,
    required BuildContext context,
    VoidCallback? onTitleTap,
    VoidCallback? onContractTap,
    String? imageName,
    String? imageAmount = '421 DHS',
  }) {
    // التحقق من أن الرابط ليس "No Image"
    ImageProvider<Object> getImageProvider() {
      if (imageUrl == 'No Image' || imageUrl.contains('No Image')) {
        return const AssetImage(
          'assets/images/no_image.png',
        ); // استخدم صورة افتراضية
      }
      if (isasset) {
        return AssetImage(imageUrl);
      } else {
        return NetworkImage(imageUrl);
      }
    }

    void _showFullImagess(
      String imageUrl, {
      String name = 'name of the image',
      String Amount = '421 DHS ',
      String date = '20/02/2026 ',
    }) {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Container(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F0E6),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.arrow_back_ios_new, size: 16),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          S.of(context).damarota,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () async {
                            await Future.delayed(
                              const Duration(milliseconds: 300),
                            );
                            await shareReceiptPreviewAsPdf();
                          },
                          child: Row(
                            children: [
                              const Icon(Icons.share_outlined, size: 16),
                              SizedBox(width: 4.w),
                              Text(
                                S.of(context).share,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                RepaintBoundary(
                  key: _receiptPreviewKey,
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: ReceiptOverlay(
                      image: getImageProvider(),
                      date: date.length > 10 ? date.substring(0, 10) : date,
                      name: name,
                      amount: Amount,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Stack(
          alignment: AlignmentDirectional.bottomEnd,
          children: [
            GestureDetector(
              onTap: () {
                if ((widget.userProfile?.imageReceipt == 'No Image' ||
                    widget.userProfile!.imageReceipt!.contains('No Image'))) {
                  Constants.showToast(
                    msg: S
                        .of(context)
                        .footerActivateReceiptFirst, // ✅ FIX: was hardcoded English
                  );
                } else if (title != S.of(context).footerContract &&
                    widget.userProfile?.receiptStatus ==
                        SubscriptionStepStatus.UserSubmitted) {
                  Constants.showErrorDialog(
                    context: context,
                    msg: S.of(context).footerCannotModifyReceipt,
                  );
                } else {
                  title != S.of(context).footerContract
                      ? _showFullImagess(
                          imageUrl,
                          name:
                              "${widget.userProfile?.firstName} ${widget.userProfile?.lastName}" ??
                              'name of the image',
                          Amount: imageAmount ?? 'Amount ',
                          date: widget.userProfile?.dateTime ?? 'date ',
                        )
                      : onContractTap!();
                }
              },
              child: Container(
                width: 70.0.w,
                height: 70.0.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0.r),
                  image: DecorationImage(
                    image: getImageProvider(),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
        verticalSpace(5),
        GestureDetector(
          onTap: onTitleTap,
          child: Column(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                  color: onTitleTap != null
                      ? Theme.of(context).textTheme.bodyLarge!.color
                      : ColorsManager.deepGold(context),
                  decoration: onTitleTap != null
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
                textAlign: TextAlign.center,
              ),
              if (statusNote != null)
                Text(
                  statusNote,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class PersonalImagesUpdate extends StatefulWidget {
  const PersonalImagesUpdate({super.key, this.userProfile});

  final UserProfile? userProfile;

  @override
  State<PersonalImagesUpdate> createState() => _PersonalImagesUpdateState();
}

class _PersonalImagesUpdateState extends State<PersonalImagesUpdate> {
  bool isLogoRemoved = false;
  bool isCoverRemoved = false;
  bool isidRemoved = false;
  bool isLicenseRemoved = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateSubCubit, UpdateSubState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        var cubit = UpdateSubCubit.get(context);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Logo (دائماً يظهر، فـ Spacer ثابت قبله)
            const Spacer(),
            (widget.userProfile?.imageLogo != null && !isLogoRemoved)
                ? Column(
                    children: [
                      _buildProfileImageWidget(
                        imageUrl:
                            "${ApiConstants.imageApi}${widget.userProfile?.imageLogo}",
                        title: S.of(context).profileLogoPhoto,
                        onRemove: () {
                          setState(() {
                            isLogoRemoved = true;
                            removeProfileImage();
                          });
                        },
                        onPick: _showProfileImageSourceBottomSheet,
                        context: context,
                      ),
                    ],
                  )
                : PickImage(
                    title: S.of(context).profileLogoPhoto,
                    imageFile: cubit.profileImageFile,
                    getGalleryImage: _showProfileImageSourceBottomSheet,
                    removeImage: removeProfileImage,
                  ),
            const Spacer(),

            // Cover (دائماً يظهر، فـ Spacer ثابت قبله)
            (widget.userProfile?.imageCover != null && !isCoverRemoved)
                ? _buildProfileImageWidget(
                    imageUrl:
                        "${ApiConstants.imageApi}${widget.userProfile?.imageCover}",
                    title: S.of(context).profileCoverPhoto,
                    onRemove: () {
                      setState(() {
                        isCoverRemoved = true;
                        removeCoverImage();
                      });
                    },
                    onPick: _showCoverImageSourceBottomSheet,
                    context: context,
                  )
                : PickImage(
                    title: S.of(context).profileCoverPhoto,
                    imageFile: cubit.coverImageFile,
                    getGalleryImage: _showCoverImageSourceBottomSheet,
                    removeImage: removeCoverImage,
                  ),
            const Spacer(),

            // ID مع Spacer مرتبط
            if (cubit.isAllowedToUpload('ID', subType)) ...[
              if (widget.userProfile?.imageID != null && !isidRemoved)
                _buildProfileImageWidget(
                  imageUrl:
                      "${ApiConstants.imageApi}${widget.userProfile?.imageID}",
                  title: S.of(context).footerVerification,
                  onRemove: () {
                    setState(() {
                      isidRemoved = true;
                      removeIdImage();
                    });
                  },
                  onPick: _showIdImageSourceBottomSheet,
                  context: context,
                )
              else
                PickImage(
                  title: S.of(context).footerVerification,
                  imageFile: cubit.idImageFile,
                  getGalleryImage: _showIdImageSourceBottomSheet,
                  removeImage: removeIdImage,
                ),
              const Spacer(),
            ],

            // Trade License مع Spacer مرتبط
            if (cubit.isAllowedToUploadLicense(subType)) ...[
              if (widget.userProfile?.imageLicense != null && !isLicenseRemoved)
                _buildProfileImageWidget(
                  imageUrl:
                      "${ApiConstants.imageApi}${widget.userProfile?.imageLicense}",
                  title: S.of(context).footerTradeLicense,
                  onRemove: () {
                    setState(() {
                      isLicenseRemoved = true;
                      removeTradeImage();
                    });
                  },
                  onPick: _showTradeImageSourceBottomSheet,
                  context: context,
                )
              else
                PickImage(
                  title: S.of(context).footerTradeLicense,
                  imageFile: cubit.ImageLicense,
                  getGalleryImage: _showTradeImageSourceBottomSheet,
                  removeImage: removeTradeImage,
                ),
              const Spacer(),
            ],
          ],
        );
      },
    );
  }

  final ImagePicker picker = ImagePicker();
  String profileImageUrl = '';
  XFile? profileImage;
  File? profileImageFile;

  void _showProfileImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryProfileImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraProfileImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> getGalleryProfileImage() async {
    profileImage = await picker.pickImage(source: ImageSource.gallery);
    if (profileImage != null) {
      setState(() {
        UpdateSubCubit.get(context).profileImageFile = File(profileImage!.path);
        UpdateSubCubit.get(context).isImageLogoModified = true;
        log(UpdateSubCubit.get(context).profileImageFile!.path);
      });
    }
  }

  Future<void> getCameraProfileImage() async {
    profileImage = await picker.pickImage(source: ImageSource.camera);
    if (profileImage != null) {
      setState(() {
        UpdateSubCubit.get(context).profileImageFile = File(profileImage!.path);
        UpdateSubCubit.get(context).isImageLogoModified = true;
        log(UpdateSubCubit.get(context).profileImageFile!.path);
      });
    }
  }

  void removeProfileImage() {
    setState(() {
      UpdateSubCubit.get(context).profileImageFile = null;
      UpdateSubCubit.get(context).isImageLogoModified = true;
      context.read<UpdateSubCubit>().profileImageFile = null;
    });
  }

  ///cover
  String coverImageUrl = '';
  XFile? coverImage;
  File? coverImageFile;

  Future<void> getGalleryCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.gallery);
    if (coverImage != null) {
      setState(() {
        UpdateSubCubit.get(context).coverImageFile = File(coverImage!.path);
        UpdateSubCubit.get(context).isImageCoverModified = true;
        log(UpdateSubCubit.get(context).coverImageFile!.path);
      });
    }
  }

  Future<void> getCameraCoverImage() async {
    coverImage = await picker.pickImage(source: ImageSource.camera);
    if (coverImage != null) {
      setState(() {
        UpdateSubCubit.get(context).coverImageFile = File(coverImage!.path);
        UpdateSubCubit.get(context).isImageCoverModified = true;
        log(UpdateSubCubit.get(context).coverImageFile!.path);
      });
    }
  }

  void _showCoverImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryCoverImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraCoverImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void removeCoverImage() {
    setState(() {
      UpdateSubCubit.get(context).isImageCoverModified = true;
      UpdateSubCubit.get(context).coverImageFile = null;
    });
  }

  ///id
  String idImageUrl = '';
  XFile? idImage;
  File? idImageFile;

  Future<void> getGalleryIdImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUpload('ID', subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadIDCopy,
      );
      return;
    }

    idImage = await picker.pickImage(source: ImageSource.gallery);
    if (idImage != null) {
      setState(() {
        UpdateSubCubit.get(context).idImageFile = File(idImage!.path);
        UpdateSubCubit.get(context).isImageIDModified = true;
        print(UpdateSubCubit.get(context).idImageFile!.path);
      });
    }
  }

  Future<void> getCameraIdImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUpload('ID', subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadIDCopy,
      );
      return;
    }

    idImage = await picker.pickImage(source: ImageSource.camera);
    if (idImage != null) {
      setState(() {
        UpdateSubCubit.get(context).idImageFile = File(idImage!.path);
        UpdateSubCubit.get(context).isImageIDModified = true;
        print(UpdateSubCubit.get(context).idImageFile!.path);
      });
    }
  }

  void _showIdImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryIdImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraIdImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void removeIdImage() {
    setState(() {
      UpdateSubCubit.get(context).idImageFile = null;
      UpdateSubCubit.get(context).isImageIDModified = true;
      context.read<UpdateSubCubit>().idImageFile = null;
    });
  }

  String tradeImageUrl = '';
  XFile? tradeImage;
  File? tradeImageFile;

  Future<void> getGalleryTradeImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUpload('License', subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadTradeLicense,
      );
      return;
    }
    tradeImage = await picker.pickImage(source: ImageSource.gallery);
    if (tradeImage != null) {
      setState(() {
        UpdateSubCubit.get(context).ImageLicense = File(tradeImage!.path);
        UpdateSubCubit.get(context).isImageLicenseModified = true;
        print(UpdateSubCubit.get(context).ImageLicense!.path);
        // context.read<RegisterCubit>().imageCover = File(coverImage!.path);
      });
    } else {}
  }

  Future<void> getCameraTradeImage() async {
    final cubit = UpdateSubCubit.get(context);
    if (!cubit.isAllowedToUpload('License', subType)) {
      Constants.showErrorDialog(
        context: context,
        msg: S.of(context).footerNotAllowedUploadTradeLicense,
      );
      return;
    }
    tradeImage = await picker.pickImage(source: ImageSource.camera);
    if (tradeImage != null) {
      setState(() {
        UpdateSubCubit.get(context).ImageLicense = File(tradeImage!.path);
        UpdateSubCubit.get(context).isImageLicenseModified = true;
        print(UpdateSubCubit.get(context).ImageLicense!.path);
      });
    }
  }

  void _showTradeImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text(S.of(context).chooseFromGallery),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getGalleryTradeImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text(S.of(context).takeFromCamera),
                onTap: () async {
                  Navigator.of(context).pop();
                  await getCameraTradeImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text(S.of(context).cancel),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void removeTradeImage() {
    setState(() {
      UpdateSubCubit.get(context).ImageLicense = null;
      UpdateSubCubit.get(context).isImageLicenseModified = true;
      // context.read<RegisterCubit>().ImageLicense = null;
    });
  }
}

Widget _buildProfileImageWidget({
  required String imageUrl,
  bool isasset = false,
  required String title,
  String? statusNote,
  required VoidCallback onRemove,
  required VoidCallback onPick,
  required BuildContext context,
  VoidCallback? onTitleTap,
  VoidCallback? onContractTap,
}) {
  // التحقق من أن الرابط ليس "No Image"
  ImageProvider<Object> getImageProvider() {
    if (imageUrl == 'No Image' || imageUrl.contains('No Image')) {
      return const AssetImage(
        'assets/images/no_image.png',
      ); // استخدم صورة افتراضية
    }
    if (isasset) {
      return AssetImage(imageUrl);
    } else {
      return NetworkImage(imageUrl);
    }
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent, // خلفية شفافة
        child: InteractiveViewer(
          panEnabled: true, // يسمح بالتحريك
          minScale: 0.5,
          maxScale: 4.0,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (context, url) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
        ),
      ),
    );
  }

  return Column(
    children: [
      Stack(
        alignment: AlignmentDirectional.bottomEnd,
        children: [
          GestureDetector(
            onTap: () {
              // إذا الصورة موجودة وعليها رابط صحيح، عرضها فول سكرين
              if (imageUrl != 'No Image' && !imageUrl.contains('No Image')) {
                title != S.of(context).footerContract
                    ? _showFullImage(imageUrl)
                    : onContractTap!();
              }
            },
            child: Container(
              width: 70.0.w,
              height: 70.0.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0.r),
                image: DecorationImage(
                  image: getImageProvider(),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          if (title != S.of(context).footerContract &&
              title != S.of(context).footerReceipt)
            Positioned(
              right: -5.w,
              bottom: -5.w,
              child: IconButton(
                onPressed: onRemove,
                icon: CircleAvatar(
                  radius: 15.0.w,
                  backgroundColor: Colors.black,
                  child: FaIcon(
                    FontAwesomeIcons.xmark,
                    color: Colors.white,
                    size: 13.0.w,
                  ),
                ),
              ),
            ),
        ],
      ),
      verticalSpace(5),
      GestureDetector(
        onTap: onTitleTap,
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.bold,
                color: onTitleTap != null
                    ? Theme.of(context).textTheme.bodyLarge!.color
                    : ColorsManager.deepGold(context),
                decoration: onTitleTap != null
                    ? TextDecoration.underline
                    : TextDecoration.none,
              ),
              textAlign: TextAlign.center,
            ),
            if (statusNote != null)
              Text(
                statusNote,
                style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    ],
  );
}

class ReceiptOverlay extends StatelessWidget {
  final ImageProvider image;
  final String date;
  final String name;
  final String amount;

  // نسبة أبعاد الصورة الحقيقية (1242 x 798)
  static const double _imageAspectRatio = 1242 / 798;

  const ReceiptOverlay({
    super.key,
    required this.image,
    required this.date,
    required this.name,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _imageAspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          Widget field({
            required double xFraction,
            required double yFraction,
            required String text,
          }) {
            return Positioned(
              left: xFraction * w,
              top: yFraction * h,
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 0.022 * h, // بيكبر/يصغر مع حجم الصورة نفسها
                ),
              ),
            );
          }

          return Stack(
            children: [
              // fit: fill آمن هنا لأن AspectRatio فرض نفس نسبة الصورة على الحاوية
              Image(image: image, width: w, height: h, fit: BoxFit.fill),
              field(xFraction: 0.757, yFraction: 0.298, text: date),
              field(xFraction: 0.306, yFraction: 0.407, text: name),
              field(xFraction: 0.209, yFraction: 0.466, text: '$amount DHS'),
            ],
          );
        },
      ),
    );
  }
}
