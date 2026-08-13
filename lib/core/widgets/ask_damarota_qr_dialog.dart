import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../shared_constants.dart';

class AskDamarotaQrDialog extends StatelessWidget {
  final String phoneNumber;
  final String title;
  final String? logoAssetPath;

  const AskDamarotaQrDialog({
    super.key,
    required this.phoneNumber,
    this.title = 'damarota',
    this.logoAssetPath,
  });

  String get waLink => 'https://wa.me/$phoneNumber';

  Future<bool> _openWhatsapp(BuildContext context) async {
    final cleanPhone =
        phoneNumber.replaceAll('+', '').replaceAll(' ', '').trim();

    final whatsappUri = Uri.parse('whatsapp://send?phone=$cleanPhone');
    final waMeUri = Uri.parse('https://wa.me/$cleanPhone');

    try {
      final openedWhatsapp = await launchUrl(
        whatsappUri,
        mode: LaunchMode.externalApplication,
      );

      if (openedWhatsapp) return true;

      final openedWeb = await launchUrl(
        waMeUri,
        mode: LaunchMode.externalApplication,
      );

      if (openedWeb) return true;

      Constants.showToast(
        msg: 'Could not open WhatsApp',
        color: Colors.red,
      );
      return false;
    } catch (_) {
      try {
        final openedWeb = await launchUrl(
          waMeUri,
          mode: LaunchMode.externalApplication,
        );

        if (openedWeb) return true;

        Constants.showToast(
          msg: 'Could not open WhatsApp',
          color: Colors.red,
        );
        return false;
      } catch (_) {
        Constants.showToast(
          msg: 'Could not open WhatsApp',
          color: Colors.red,
        );
        return false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        margin: const EdgeInsets.only(top: 34),
        padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyles.font16BlackBold(context),
            ),
            const SizedBox(height: 6),
            Text(
              'wa.me/$phoneNumber',
              style: TextStyles.font14BlackBold(context).copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              S.of(context).whatsAppBusinessAccount,
              style: TextStyles.font13BlackBold(context).copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: QrImageView(
                data: waLink,
                version: QrVersions.auto,
                size: 220,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              S.of(context).scanThisCodeToStartWhatsappChat,
              textAlign: TextAlign.center,
              style: TextStyles.font13BlackBold(context).copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: AppTextButton(
                buttonText: S.of(context).openWhatsapp,
                backgroundColor: ColorsManager.deepGold(context),
                textStyle: TextStyles.font16BlackBold(context),
                onPressed: () async {
                  final opened = await _openWhatsapp(context);

                  if (opened && context.mounted) {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showAskDamarotaQrDialog(
  BuildContext context, {
  required String phoneNumber,
  String title = 'damarota',
}) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => AskDamarotaQrDialog(
      phoneNumber: phoneNumber,
      title: title,
    ),
  );
}
