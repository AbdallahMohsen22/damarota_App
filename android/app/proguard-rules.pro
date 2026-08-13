## Note: This file is not required for flutter_local_notifications v19 and higher
#
### Gson rules
## Gson uses generic type information stored in a class file when working with fields. Proguard
## removes such information by default, so configure it to keep all of it.
#-keepattributes Signature
#
## For using GSON @Expose annotation
#-keepattributes *Annotation*
#
## Gson specific classes
#-dontwarn sun.misc.**
##-keep class com.google.gson.stream.** { *; }
#
## Prevent proguard from stripping interface information from TypeAdapter, TypeAdapterFactory,
## JsonSerializer, JsonDeserializer instances (so they can be used in @JsonAdapter)
#-keep class * extends com.google.gson.TypeAdapter
#-keep class * implements com.google.gson.TypeAdapterFactory
#-keep class * implements com.google.gson.JsonSerializer
#-keep class * implements com.google.gson.JsonDeserializer
#-keep class com.dexterous.flutterlocalnotifications.** { *; }
#-keep class androidx.core.app.** { *; }
#
## Prevent R8 from leaving Data object members always null
#-keepclassmembers,allowobfuscation class * {
#  @com.google.gson.annotations.SerializedName <fields>;
#}
#
## Retain generic signatures of TypeToken and its subclasses with R8 version 3.0 and higher.
#-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
#-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# ================================
# Keep Attributes
# ================================
-keepattributes Signature
-keepattributes *Annotation*

# ================================
# Gson rules
# ================================
-dontwarn com.google.gson.**
-keep class com.google.gson.** { *; }

# ================================
# Firebase Rules
# ================================
-dontwarn com.google.firebase.**
-keep class com.google.firebase.** { *; }
-keep class io.flutter.plugins.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# ================================
# Video Player & Video Thumbnail
# ================================
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class xyz.justsoft.video_thumbnail.** { *; }

# ================================
# Retrofit / Dio / JSON Serialization
# ================================
-keep class retrofit2.** { *; }
-keep class okhttp3.** { *; }
-keep class com.elsaleh.damarota_new.models.** { *; }
-keepclassmembers class * {
    @retrofit2.http.* <methods>;
}

# ================================
# Shared Preferences
# ================================
-keep class androidx.preference.** { *; }

# ================================
# Fonts & Icon Fonts
# ================================
-keep class com.joanzapata.iconify.** { *; }
-keep class com.mikepenz.iconics.** { *; }
-keep class androidx.core.** { *; }
-dontwarn androidx.core.**
-dontwarn kotlinx.metadata.**
-keep class kotlinx.metadata.** { *; }

# ================================
# Freezed / JsonSerializable Models & Enums
# ================================
-keep class com.elsaleh.damarota_new.models.** { *; }
-keepclassmembers class com.elsaleh.damarota_new.models.** { *; }
-keep enum com.elsaleh.damarota_new.models.** { *; }

# ================================
# Flutter Plugin Rules
# ================================
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.embedding.** { *; }
-dontwarn io.flutter.embedding.**
-dontwarn io.flutter.plugins.**
-keep class dev.flutter.** { *; }

# ================================
# Other Libraries / Safety
# ================================
-keep class animate_do.** { *; }
-keep class auto_size_text.** { *; }
-keep class cached_network_image.** { *; }
-keep class carousel_slider_plus.** { *; }
-keep class choice.** { *; }
-keep class clipboard.** { *; }
-keep class device_preview.** { *; }
-keep class dio.** { *; }
-keep class dropdown_button2.** { *; }
-keep class equatable.** { *; }
-keep class flutter_bloc.** { *; }
-keep class flutter_local_notifications.** { *; }
-keep class flutter_screenutil.** { *; }
-keep class flutter_svg.** { *; }
-keep class fluttertoast.** { *; }
-keep class font_awesome_flutter.** { *; }
-keep class get.** { *; }
-keep class get_it.** { *; }
-keep class googleapis_auth.** { *; }
-keep class group_button.** { *; }
-keep class hexcolor.** { *; }
-keep class http.** { *; }
-keep class iconly.** { *; }
-keep class image_picker.** { *; }
-keep class intl_phone_field.** { *; }
-keep class json_annotation.** { *; }
-keep class json_serializable.** { *; }
-keep class location.** { *; }
-keep class logger.** { *; }
-keep class multiselect.** { *; }
-keep class percent_indicator.** { *; }
-keep class pinput.** { *; }
-keep class pretty_dio_logger.** { *; }
-keep class scroll_to_hide.** { *; }
-keep class share_plus.** { *; }
-keep class shared_preferences.** { *; }
-keep class smooth_page_indicator.** { *; }
-keep class speech_to_text.** { *; }
-keep class url_launcher.** { *; }
-keep class uuid.** { *; }
-keep class video_player.** { *; }
-keep class lottie.** { *; }
-keep class animated_text_kit.** { *; }
-keep class story_view.** { *; }
-keep class video_thumbnail.** { *; }
-keep class shimmer.** { *; }
-keep class google_fonts.** { *; }
-keep class visibility_detector.** { *; }
