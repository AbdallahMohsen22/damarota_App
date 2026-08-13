import 'package:cached_network_image/cached_network_image.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
class CommunityFollowersWidget extends StatelessWidget {
  const CommunityFollowersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal:8.0.w, vertical: 2.0.h),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),

            child: CachedNetworkImage(  //معتمد حجم الصورة هنا
              imageUrl:
              "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQaZ4RnFzv5gwqycsWjhedT3ChjjTXP0eR1ug&usqp=CAU",
              fit: BoxFit.fill,
              height: 45,
              width: 60,
              placeholder: (context, url) => const Center(
                child: Text(
                  'Loading ...',
                  style: TextStyle(color: Colors.green, fontSize: 15.0),
                ),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),

            //Image.network(widget.product.imageUrl)
          ),
          const SizedBox(
            width: 10.0,
          ),
          Text(
            "Mawater Motor",
            style:
             MediaQuery.of(context).size.width <= 360? TextStyles.font14BlackBold(context): MediaQuery.of(context).size.width < 390? TextStyles.font14BlackBold(context):TextStyles.font15BlackBold(context),

          ),
          const Spacer(),
         TextButton(
      style: ButtonStyle(
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
        backgroundColor:  MaterialStatePropertyAll(
           ColorsManager.mainBlue(context),
        ),
        padding: MaterialStateProperty.all<EdgeInsets>(
          EdgeInsets.symmetric(
            horizontal:  8.w,
            vertical:  8.h,
          ),
        ),
        fixedSize: MaterialStateProperty.all(
          Size( 90.w, 25.h),
        ),
      ),
      onPressed: (){

      },
      child: Text(
        'Add Friend',
        style: TextStyles.font13WhiteRegular(context),
      ),
    ),






        ],
      ),
    );
  }
}

class CommunitySubscriberWidget extends StatelessWidget {
  const CommunitySubscriberWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.0.w,vertical: 2.0.h),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),

            child: CachedNetworkImage(
              imageUrl:
              "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQaZ4RnFzv5gwqycsWjhedT3ChjjTXP0eR1ug&usqp=CAU",
              fit: BoxFit.fill,
              height: 45,
              width: 60,
              placeholder: (context, url) => const Center(
                child: Text(
                  'Loading ...',
                  style: TextStyle(color: Colors.green, fontSize: 15.0),
                ),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),

            //Image.network(widget.product.imageUrl)
          ),
          const SizedBox(
            width: 10.0,
          ),
          Text(
            "Mawater Motor",
            style:
            MediaQuery.of(context).size.width <= 360? TextStyles.font14BlackBold(context): MediaQuery.of(context).size.width < 390? TextStyles.font14BlackBold(context):TextStyles.font15BlackBold(context),

          ),
          const Spacer(),

          TextButton(
      style: ButtonStyle(
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
        backgroundColor:  MaterialStatePropertyAll(
           ColorsManager.mainBlue(context),
        ),
        padding: MaterialStateProperty.all<EdgeInsets>(
          EdgeInsets.symmetric(
            horizontal:  8.w,
            vertical:  8.h,
          ),
        ),
        fixedSize: MaterialStateProperty.all(
          Size( 90.w, 25.h),
        ),
      ),
      onPressed: (){

      },
      child: Text(
        'Follow',
        style: TextStyles.font13WhiteRegular(context),
      ),
    ),


        ],
      ),
    );
  }
}


