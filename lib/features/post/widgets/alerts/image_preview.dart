import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/networking/api_constants.dart';

void showImageDialog(BuildContext context, String imageUrl) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        // ✅ FIX: Theme-aware dialog background
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                              fit: BoxFit.fill,
                              errorWidget: (context, url, error) => Icon(
                                Icons.error_outline,
                                // ✅ FIX: Theme-aware error icon color
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                              placeholder: (context, url) => const Center(
                                child: CupertinoActivityIndicator(),
                              ),
                            )
                          : SizedBox(
                              width: MediaQuery.of(context).size.width,
                              height: MediaQuery.of(context).size.height,
                              child: CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.contain,
                                placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.error,
                                  // ✅ FIX: Theme-aware error icon color
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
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
                          icon: Icon(
                            Icons.close,
                            // ✅ FIX: Theme-aware close icon color
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                          ),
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
