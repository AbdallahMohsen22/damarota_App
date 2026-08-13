import 'package:damarota_new/core/helpers/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

const titilliumRegular = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
);
const titleRegular = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontWeight: FontWeight.w500,
  fontSize: Dimensions.paddingSizeDefault,

);
const titleHeader = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontWeight: FontWeight.w600,
  fontSize: Dimensions.paddingSizeDefault,

);
const titilliumSemiBold = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
  fontWeight: FontWeight.w600,
);

const titilliumBold = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
  fontWeight: FontWeight.w700,
);
const titilliumItalic = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
  fontStyle: FontStyle.italic,
);

const textRegular = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
);

const textMedium = TextStyle(
    fontFamily: 'SF-Pro-Rounded-Regular',
    fontSize: Dimensions.paddingSizeDefault,
    fontWeight: FontWeight.w500
);
const textBold = TextStyle(
    fontFamily: 'SF-Pro-Rounded-Regular',
    fontSize: Dimensions.paddingSizeDefault,
    fontWeight: FontWeight.w600
);

const robotoBold = TextStyle(
  fontFamily: 'SF-Pro-Rounded-Regular',
  fontSize: Dimensions.paddingSizeDefault,
  fontWeight: FontWeight.w700,
);


// class ThemeShadow {
//   static List <BoxShadow> getShadow(BuildContext context) {
//     List<BoxShadow> boxShadow =  [BoxShadow(color: Provider.of<ThemeProvider>(context, listen: false).darkTheme? Colors.black26:
//     Theme.of(context).primaryColor.withOpacity(.075), blurRadius: 5,spreadRadius: 1,offset: const Offset(1,1))];
//     return boxShadow;
//   }
// }