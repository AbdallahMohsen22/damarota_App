import 'dart:developer';
import 'dart:io';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/pick_image_item.dart';
import 'package:damarota_new/features/auth/register/widgets/contract/cont.dart';
import 'package:damarota_new/features/auth/register/widgets/contract/recpt.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../../core/helpers/spacing.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../../generated/l10n.dart';
import '../../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
import '../../../home/screens/damarota_page_screens/profile_subscriber_screen/cubit/update_sub_cubit.dart';
import '../../../home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/cubit/agreements_cubit.dart';
import '../../../home/screens/damarota_page_screens/profile_subscriber_screen/sub_contract/enum/agreement_enum.dart';
import '../cubit/register_subsc_cuibt.dart';
import '../cubit/register_cubit.dart';

class RegisterFooter extends StatefulWidget {
  final UserProfile? userProfile;
  final bool isRegistrationMode;

  const RegisterFooter({
    super.key,
    this.userProfile,
    this.isRegistrationMode = false,
  });

  @override
  State<RegisterFooter> createState() => _RegisterFooterState();
}

class _RegisterFooterState extends State<RegisterFooter> {
  bool isContractRemoved = false;
  bool isReceiptRemoved = false;

  bool _canEnterStep(SubscriptionStepStatus? status) {
    return status == null || status == SubscriptionStepStatus.NotStarted;
  }

  @override
  Widget build(BuildContext context) {
    // In registration mode, listen to RegisterSubsCubits for state updates
    if (widget.isRegistrationMode) {
      return BlocBuilder<RegisterSubsCubits, RegisterStates>(
        builder: (context, registerState) {
          return BlocConsumer<UpdateSubCubit, UpdateSubState>(
            listener: (context, state) {
              // TODO: implement listener
            },
            builder: (context, state) {
              var cubit = UpdateSubCubit.get(context);

              // Check if data is saved in registration mode
              bool contractDataSaved = false;
              bool receiptDataSaved = false;
              try {
                final registerCubit = RegisterSubsCubits.get(context);
                contractDataSaved = registerCubit.contractDataSaved;
                receiptDataSaved = registerCubit.receiptDataSaved;
              } catch (e) {
                // RegisterSubsCubits not available
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Spacer(),

                  (widget.userProfile?.imageContract != null &&
                          !isContractRemoved)
                      ? _buildProfileImageWidget(
                          imageUrl:
                              "${ApiConstants.imageApi}${widget.userProfile?.imageContract}",
                          title: S.of(context).footerContract,
                          statusNote:
                              widget.userProfile?.contractStatus ==
                                  SubscriptionStepStatus.UserSubmitted
                              ? S.of(context).footerWaitingApproval
                              : null,
                          isDataSaved: contractDataSaved,
                          onRemove: () {
                            setState(() {
                              isContractRemoved = true;
                              removecontractImage();
                            });
                          },
                          onPick: getGallerycontractImage,
                          onTitleTap: () {
                            final contractStatus =
                                widget.userProfile?.contractStatus;
                            // Allow navigation for registration flow or when status is NotStarted/UserSubmitted
                            if (_canEnterStep(contractStatus) ||
                                contractStatus ==
                                    SubscriptionStepStatus.UserSubmitted ||
                                widget.userProfile == null) {
                              // In registration mode, always allow navigation (user can save data in the screen)
                              _navigateToContractScreen(context);
                            } else {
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
                          getGalleryImage: () =>
                              _navigateToContractScreen(context),
                          removeImage: removecontractImage,
                          isDataSaved: contractDataSaved,
                          onTitleTap: () {
                            // In registration mode, always allow navigation (user can save data in the screen)
                            _navigateToContractScreen(context);
                          },
                        ),

                  const Spacer(),
                  // Receipt Photo
                  (widget.userProfile?.imageReceipt != null &&
                          !isReceiptRemoved)
                      ? _buildProfileImageWidget(
                          imageUrl:
                              "${ApiConstants.imageApi}${widget.userProfile?.imageReceipt}",
                          title: S.of(context).footerReceipt,
                          statusNote:
                              widget.userProfile?.receiptStatus ==
                                  SubscriptionStepStatus.UserSubmitted
                              ? S.of(context).footerWaitingApproval
                              : null,
                          isDataSaved: receiptDataSaved,
                          onRemove: () {
                            setState(() {
                              isReceiptRemoved = true;
                              removereceiptImage();
                            });
                          },
                          onPick: getGalleryreceiptImage,
                          onTitleTap: () {
                            final receiptStatus =
                                widget.userProfile?.receiptStatus;
                            // Allow navigation for registration flow or when status is NotStarted/UserSubmitted
                            if (_canEnterStep(receiptStatus) ||
                                receiptStatus ==
                                    SubscriptionStepStatus.UserSubmitted ||
                                widget.userProfile == null) {
                              // In registration mode, always allow navigation (user can save data in the screen)
                              _navigateToReceiptScreen(context);
                            } else {
                              Constants.showErrorDialog(
                                context: context,
                                msg: S.of(context).footerCannotModifyReceipt,
                              );
                            }
                          },
                          context: context,
                        )
                      : PickImage(
                          title: S.of(context).footerReceipt,
                          imageFile: cubit.ImageReceipt,
                          getGalleryImage: () =>
                              _navigateToReceiptScreen(context),
                          removeImage: removereceiptImage,
                          isDataSaved: receiptDataSaved,
                          onTitleTap: () {
                            // In registration mode, always allow navigation (user can save data in the screen)
                            _navigateToReceiptScreen(context);
                          },
                        ),

                  const Spacer(),
                ],
              );
            },
          );
        },
      );
    }

    // Normal mode (not registration)
    return BlocConsumer<UpdateSubCubit, UpdateSubState>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        var cubit = UpdateSubCubit.get(context);
        // In normal mode, saved status is not tracked
        bool contractDataSaved = false;
        bool receiptDataSaved = false;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Spacer(),

            (widget.userProfile?.imageContract != null && !isContractRemoved)
                ? _buildProfileImageWidget(
                    imageUrl:
                        "${ApiConstants.imageApi}${widget.userProfile?.imageContract}",
                    title: S.of(context).footerContract,
                    statusNote:
                        widget.userProfile?.contractStatus ==
                            SubscriptionStepStatus.UserSubmitted
                        ? S.of(context).footerWaitingApproval
                        : null,
                    isDataSaved: contractDataSaved,
                    onRemove: () {
                      setState(() {
                        isContractRemoved = true;
                        removecontractImage();
                      });
                    },
                    onPick: getGallerycontractImage,
                    onTitleTap: () {
                      final contractStatus = widget.userProfile?.contractStatus;
                      // Allow navigation for registration flow or when status is NotStarted/UserSubmitted
                      if (_canEnterStep(contractStatus) ||
                          contractStatus ==
                              SubscriptionStepStatus.UserSubmitted ||
                          widget.userProfile == null) {
                        // In registration mode, always allow navigation (user can save data in the screen)
                        _navigateToContractScreen(context);
                      } else {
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
                    isDataSaved: contractDataSaved,
                    onTitleTap: () {
                      // In registration mode, always allow navigation (user can save data in the screen)
                      _navigateToContractScreen(context);
                    },
                  ),

            const Spacer(),
            // Receipt Photo
            (widget.userProfile?.imageReceipt != null && !isReceiptRemoved)
                ? _buildProfileImageWidget(
                    imageUrl:
                        "${ApiConstants.imageApi}${widget.userProfile?.imageReceipt}",
                    title: S.of(context).footerReceipt,
                    statusNote:
                        widget.userProfile?.receiptStatus ==
                            SubscriptionStepStatus.UserSubmitted
                        ? S.of(context).footerWaitingApproval
                        : null,
                    isDataSaved: receiptDataSaved,
                    onRemove: () {
                      setState(() {
                        isReceiptRemoved = true;
                        removereceiptImage();
                      });
                    },
                    onPick: getGalleryreceiptImage,
                    onTitleTap: () {
                      final receiptStatus = widget.userProfile?.receiptStatus;
                      // Allow navigation for registration flow or when status is NotStarted/UserSubmitted
                      if (_canEnterStep(receiptStatus) ||
                          receiptStatus ==
                              SubscriptionStepStatus.UserSubmitted ||
                          widget.userProfile == null) {
                        // In registration mode, always allow navigation (user can save data in the screen)
                        _navigateToReceiptScreen(context);
                      } else {
                        Constants.showErrorDialog(
                          context: context,
                          msg: S.of(context).footerCannotModifyReceipt,
                        );
                      }
                    },
                    context: context,
                  )
                : PickImage(
                    title: S.of(context).footerReceipt,
                    imageFile: cubit.ImageReceipt,
                    getGalleryImage: getGalleryreceiptImage,
                    removeImage: removereceiptImage,
                    isDataSaved: receiptDataSaved,
                    onTitleTap: () {
                      // In registration mode, always allow navigation (user can save data in the screen)
                      _navigateToReceiptScreen(context);
                    },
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

  // Helper method to navigate to Contract Screen
  void _navigateToContractScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) {
          // Try to get RegisterSubsCubits from parent context
          RegisterSubsCubits? registerCubit;
          try {
            registerCubit = RegisterSubsCubits.get(context);
          } catch (e) {
            // Not available, will handle in screen
          }

          // In registration mode, don't create AgreementsCubit
          if (widget.isRegistrationMode) {
            return registerCubit != null
                ? BlocProvider.value(
                    value: registerCubit,
                    child: ContractScreen(
                      isRegistrationMode: widget.isRegistrationMode,
                    ),
                  )
                : ContractScreen(isRegistrationMode: widget.isRegistrationMode);
          }

          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    AgreementsCubit(dio: Dio())..fetchAgreementsStatus(uId!),
              ),
              if (registerCubit != null)
                BlocProvider.value(value: registerCubit),
            ],
            child: ContractScreen(
              isRegistrationMode: widget.isRegistrationMode,
            ),
          );
        },
      ),
    );
  }

  // Helper method to navigate to Receipt Screen
  void _navigateToReceiptScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (newContext) {
          // Try to get RegisterSubsCubits from parent context
          RegisterSubsCubits? registerCubit;
          try {
            registerCubit = RegisterSubsCubits.get(context);
          } catch (e) {
            // Not available, will handle in screen
          }

          // In registration mode, don't create AgreementsCubit
          if (widget.isRegistrationMode) {
            return registerCubit != null
                ? BlocProvider.value(
                    value: registerCubit,
                    child: ReceiptScreen(
                      isRegistrationMode: widget.isRegistrationMode,
                    ),
                  )
                : ReceiptScreen(isRegistrationMode: widget.isRegistrationMode);
          }

          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    AgreementsCubit(dio: Dio())..fetchAgreementsStatus(uId!),
              ),
              if (registerCubit != null)
                BlocProvider.value(value: registerCubit),
            ],
            child: ReceiptScreen(isRegistrationMode: widget.isRegistrationMode),
          );
        },
      ),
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
                ? _buildProfileImageWidget(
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
                    onPick: getGalleryCoverImage,
                    context: context,
                  )
                : PickImage(
                    title: S.of(context).profileCoverPhoto,
                    imageFile: cubit.coverImageFile,
                    getGalleryImage: getGalleryCoverImage,
                    removeImage: removeCoverImage,
                  ),
            const Spacer(),

            // ID مع Spacer مرتبط
            if (cubit.isAllowedToUpload('ID', subType)) ...[
              if (widget.userProfile?.imageID != null && !isidRemoved)
                _buildProfileImageWidget(
                  imageUrl:
                      "${ApiConstants.imageApi}${widget.userProfile?.imageID}",
                  title: S.of(context).footerIdCopy,
                  onRemove: () {
                    setState(() {
                      isidRemoved = true;
                      removeIdImage();
                    });
                  },
                  onPick: getGalleryIdImage,
                  context: context,
                )
              else
                PickImage(
                  title: S.of(context).footerIdCopy,
                  imageFile: cubit.idImageFile,
                  getGalleryImage: getGalleryIdImage,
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
                  onPick: getGalleryTradeImage,
                  context: context,
                )
              else
                PickImage(
                  title: S.of(context).footerTradeLicense,
                  imageFile: cubit.ImageLicense,
                  getGalleryImage: getGalleryTradeImage,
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
  required String title,
  String? statusNote,
  required VoidCallback onRemove,
  required VoidCallback onPick,
  required BuildContext context,
  VoidCallback? onTitleTap,
  bool isDataSaved = false,
}) {
  // التحقق من أن الرابط ليس "No Image"
  ImageProvider<Object> getImageProvider() {
    if (imageUrl == 'No Image' || imageUrl.contains('No Image')) {
      return const AssetImage(
        'assets/images/no_image.png',
      ); // استخدم صورة افتراضية
    }
    return NetworkImage(imageUrl);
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
                _showFullImage(imageUrl);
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
            if (isDataSaved && statusNote == null)
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, size: 12.sp, color: Colors.green),
                    SizedBox(width: 4.w),
                    Text(
                      S.of(context).saved,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
