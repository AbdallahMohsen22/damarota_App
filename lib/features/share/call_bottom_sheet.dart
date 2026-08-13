import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../core/helpers/dimensions.dart';
import '../../core/widgets/custom_snackbar.dart';

class WhatsAppCallBottomSheetWidget extends StatelessWidget {
  final bool fromDialog;
  const WhatsAppCallBottomSheetWidget({super.key, this.fromDialog = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(fromDialog
              ? Dimensions.paddingSizeDefault
              : Dimensions.paddingSizeExtraLarge),
          topRight: Radius.circular(fromDialog
              ? Dimensions.paddingSizeDefault
              : Dimensions.paddingSizeExtraLarge),
          bottomLeft:
              Radius.circular(fromDialog ? Dimensions.paddingSizeDefault : 0),
          bottomRight:
              Radius.circular(fromDialog ? Dimensions.paddingSizeDefault : 0),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
              height: 3,
              width: 40,
              decoration: BoxDecoration(
                  color: Theme.of(context).highlightColor,
                  borderRadius:
                      BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
            ),
          ),
          // const Text("Call Us",style: TextStyle(fontSize: 20),),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: IconButton(
                      onPressed: () async {
                        if (await canLaunchUrlString('tel:+201202832012')) {
                          launchUrlString('tel:+201202832012');
                        } else {
                          showCustomSnackBar(
                              '${'can not launch'} +201202832012');
                        }
                      },
                      icon: Image.asset(
                        'assets/images/call_icon1.png',
                      ))),
              const SizedBox(width: Dimensions.paddingSizeExtraOverLarge),

              Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: IconButton(
                      onPressed: () async {
                        launchUrlString(
                            'https://api.whatsapp.com/send/?phone=+201202832012&text=Hello%21&type=phone_number&app_absent=0');
                        // if(await canLaunchUrlString('whatsapp://send?phone=+201080510517')) {
                        //   launchUrlString('whatsapp://send?phone=+201080510517');
                        // }else {
                        // }
                      },
                      icon: Image.asset(
                        'assets/images/whats_icon.png',
                      ))),
              const SizedBox(width: Dimensions.paddingSizeExtraOverLarge),

              // Container(
              //     width: 90,
              //     height: 90,
              //     decoration: const BoxDecoration(shape: BoxShape.circle),
              //     child: IconButton(
              //         onPressed: () {
              //           Get.toNamed(RouteHelper.getConversationRoute());
              //         },
              //         icon: Image.asset('assets/image/chat_icon1.png',
              //         )
              //     )
              // ),
            ],
          ),
        ],
      ),
    );
  }
}
