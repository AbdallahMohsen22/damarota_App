// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(error) => "فشل التسجيل: ${error}";

  static String m1(name) => "شاهد ملف ${name} الشخصي!";

  static String m2(message) => "خطأ اتصال: ${message}";

  static String m3(year) => "جميع الحقوق محفوظة . داماروتا ${year} ©";

  static String m4(percent) => "التغطية ${percent}%";

  static String m5(count) =>
      "${Intl.plural(count, one: 'منذ يوم', two: 'منذ يومين', few: 'منذ ${count} أيام', other: 'منذ ${count} يوم')}";

  static String m6(count) =>
      "${Intl.plural(count, one: 'منذ ساعة', two: 'منذ ساعتين', other: 'منذ ${count} ساعات')}";

  static String m7(count) =>
      "${Intl.plural(count, one: 'منذ دقيقة', two: 'منذ دقيقتين', other: 'منذ ${count} دقائق')}";

  static String m8(count) =>
      "${Intl.plural(count, one: 'منذ ثانية', two: 'منذ ثانيتين', other: 'منذ ${count} ثواني')}";

  static String m9(detail) => "فشل في جلب المنشورات: ${detail}";

  static String m10(detail) => "حدث خطأ غير متوقع: ${detail}";

  static String m11(message) => "خطأ: ${message}";

  static String m12(type, condition) => "فلتر: ${type} - ${condition}";

  static String m13(count) => "متابعون ${count}";

  static String m14(min, max) => "يجب أن تكون سنة البداية بين ${min} و ${max}.";

  static String m15(breadcrumb) => "(من ملفك الشخصي: ${breadcrumb})";

  static String m16(fields) => "ناقص: ${fields}";

  static String m17(amount) => "${amount} شهريًا";

  static String m18(value) => "يجب أن يكون ≥ ${value}";

  static String m19(value) => "يجب أن يكون ≤ ${value}";

  static String m20(label) => "يجب إدخال ${label}";

  static String m21(seconds) => "إعادة الإرسال خلال ${seconds} ث";

  static String m22(imageType) => "لا يمكن إزالة ${imageType} دون رفع بديل";

  static String m23(imageName) =>
      "يمكنك التحقق من حسابك برفع ${imageName}.\nهل تريد المتابعة بدونه؟";

  static String m24(imageName) => "${imageName} اختياري";

  static String m25(rentType) => "سعر ${rentType}";

  static String m26(rentType) => "رقم سعر ${rentType}";

  static String m27(count) => "تم اختيار ${count}";

  static String m28(count) => "عرض النتائج (${count})";

  static String m29(count) => "مشتركون ${count}";

  static String m30(min, max) => "يجب أن تكون سنة النهاية بين ${min} و ${max}.";

  static String m31(username) => "أنت الآن تتابع @${username}";

  static String m32(username) => "أنت الآن تتابع @${username}";

  static String m33(username) => "لقد ألغيت متابعة @${username}";

  static String m34(username) => "تم إلغاء متابعة @${username}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "about": MessageLookupByLibrary.simpleMessage("عن التطبيق"),
        "aboutCannotBeEmpty": MessageLookupByLibrary.simpleMessage(
            "النبذة لا يمكن أن تكون فارغة"),
        "aboutMe": MessageLookupByLibrary.simpleMessage("نبذتي"),
        "aboutTab": MessageLookupByLibrary.simpleMessage("عنا"),
        "account": MessageLookupByLibrary.simpleMessage("الحساب"),
        "ad": MessageLookupByLibrary.simpleMessage("اعلان"),
        "adMainImageHint": MessageLookupByLibrary.simpleMessage(
            "هذه أول صورة يراها المشترون. سيقوم نظام الذكاء الاصطناعي لدينا بتعديلها تلقائيًا لتتناسب مع تصميم المنصة."),
        "adMainImageTitle": MessageLookupByLibrary.simpleMessage(
            "الصورة الرئيسية (تظهر أولاً)"),
        "add": MessageLookupByLibrary.simpleMessage("إضافة"),
        "addAtLeastOneLink": MessageLookupByLibrary.simpleMessage(
            "يرجى إضافة رابط تواصل واحد على الأقل"),
        "addCoverImage":
            MessageLookupByLibrary.simpleMessage("أضف صورة الغلاف"),
        "addErrorOccurred":
            MessageLookupByLibrary.simpleMessage("حدث خطأ أثناء الإضافة"),
        "addFlash": MessageLookupByLibrary.simpleMessage("إضافة فلاش"),
        "addFriend": MessageLookupByLibrary.simpleMessage("إضافة صديق"),
        "addImage": MessageLookupByLibrary.simpleMessage("أضف صورة"),
        "addImages": MessageLookupByLibrary.simpleMessage("أضف صور"),
        "addJobsPost":
            MessageLookupByLibrary.simpleMessage("إضافة منشور الوظائف"),
        "addLink": MessageLookupByLibrary.simpleMessage("إضافة رابط"),
        "addMorePhotosLabel":
            MessageLookupByLibrary.simpleMessage("إضافة المزيد"),
        "addNewFlash": MessageLookupByLibrary.simpleMessage("فلاش جديد"),
        "addNewJobsPost":
            MessageLookupByLibrary.simpleMessage("منشور الوظائف جديد"),
        "addNewPlatePost":
            MessageLookupByLibrary.simpleMessage("منشور الرقم الملوكي جديد"),
        "addNewPost": MessageLookupByLibrary.simpleMessage("منشور جديد"),
        "addNewTrend": MessageLookupByLibrary.simpleMessage("ترند جديد"),
        "addPlatePost":
            MessageLookupByLibrary.simpleMessage("إضافة منشور الرقم الملوكي"),
        "addPost": MessageLookupByLibrary.simpleMessage("إضافة منشور"),
        "addPrice": MessageLookupByLibrary.simpleMessage("إضافة سعر"),
        "addReelDescription": MessageLookupByLibrary.simpleMessage(
            "ارفع فيديو وأضف عنوانًا لنشره."),
        "addReelTitle":
            MessageLookupByLibrary.simpleMessage("أضف فيديو إلى الترندات"),
        "addStoryDescription": MessageLookupByLibrary.simpleMessage(
            "ارفع قصة وأضف عنوانًا لنشرها."),
        "addStoryTitle": MessageLookupByLibrary.simpleMessage("أضف قصتك"),
        "addToTurbo": MessageLookupByLibrary.simpleMessage("إضافة إلى تربو"),
        "addTrend": MessageLookupByLibrary.simpleMessage("إضافة ترند"),
        "addTurbo": MessageLookupByLibrary.simpleMessage("إضافة تيربو"),
        "addedSuccessfully":
            MessageLookupByLibrary.simpleMessage("تمت الإضافة بنجاح"),
        "addedToTurboSuccess": MessageLookupByLibrary.simpleMessage(
            "تم إضافة الإعلان إلى تربو بنجاح لمدة 24 ساعة!"),
        "additionalImagesTitle":
            MessageLookupByLibrary.simpleMessage("صور إضافية"),
        "ads": MessageLookupByLibrary.simpleMessage("إعلانات"),
        "aed": MessageLookupByLibrary.simpleMessage("درهم إماراتي"),
        "aiForm": MessageLookupByLibrary.simpleMessage("نموذج ذكي (AI)"),
        "alertCreated":
            MessageLookupByLibrary.simpleMessage("تم إنشاء التنبيه!"),
        "alertCreatedDesc": MessageLookupByLibrary.simpleMessage(
            "سنخطرك عند إضافة سيارة مطابقة."),
        "alertCreatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("تم إنشاء التنبيه بنجاح"),
        "allRightsReserved":
            MessageLookupByLibrary.simpleMessage("جميع الحقوق محفوظة"),
        "allRoadsLeadTo":
            MessageLookupByLibrary.simpleMessage("جميع الطرق تؤدي إلى"),
        "amountHint": MessageLookupByLibrary.simpleMessage("المبلغ"),
        "android": MessageLookupByLibrary.simpleMessage("أندرويد"),
        "approved": MessageLookupByLibrary.simpleMessage("الجهات المعتمدة"),
        "areYouSureYouWantToDeleteYourAccount":
            MessageLookupByLibrary.simpleMessage(
                "هل أنت متأكد من أنك تريد حذف الحساب؟"),
        "areYouSureYouWantToLogout": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد من أنك تريد تسجيل الخروج؟"),
        "askDamarota": MessageLookupByLibrary.simpleMessage("اسأل داماروتا"),
        "askUs": MessageLookupByLibrary.simpleMessage("اسألنا"),
        "askUsLowercase": MessageLookupByLibrary.simpleMessage("اسألنا"),
        "asking": MessageLookupByLibrary.simpleMessage("حسب الطلب"),
        "askingPrice": MessageLookupByLibrary.simpleMessage("سعر حسب الطلب"),
        "auction": MessageLookupByLibrary.simpleMessage("مزاد"),
        "authConfirm": MessageLookupByLibrary.simpleMessage("تأكيد"),
        "authPhoneOrWhatsAppMissing":
            MessageLookupByLibrary.simpleMessage("رقم الهاتف أو واتساب مفقود"),
        "authPleaseAddProfileAndCoverPhotos":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إضافة صورة الملف الشخصي والغلاف"),
        "authPleaseFixErrorsInForm": MessageLookupByLibrary.simpleMessage(
            "يرجى تصحيح الأخطاء في النموذج"),
        "authRegistrationFailed": m0,
        "available": MessageLookupByLibrary.simpleMessage("المتاح"),
        "avoidReligiousPolitical": MessageLookupByLibrary.simpleMessage(
            "تجنب استخدام العبارات أو الصور الدينية أو السياسية."),
        "becomeAMember": MessageLookupByLibrary.simpleMessage("كُن عضوًا"),
        "becomeMemberCommercial": MessageLookupByLibrary.simpleMessage("تجاري"),
        "becomeMemberCommercialDesc": MessageLookupByLibrary.simpleMessage(
            "اشترك وعرض منتجاتك على التطبيق"),
        "becomeMemberFollower": MessageLookupByLibrary.simpleMessage("متابع"),
        "becomeMemberFollowerDesc": MessageLookupByLibrary.simpleMessage(
            "تابع، تسوق وتفاعل مع المنتجات"),
        "becomeMemberPersonal": MessageLookupByLibrary.simpleMessage("شخصي"),
        "becomeMemberPersonalDesc": MessageLookupByLibrary.simpleMessage(
            "اشترك، لديك مركبة تريد شراءها"),
        "becomeMemberSubscriber": MessageLookupByLibrary.simpleMessage("مشترك"),
        "becomeMemberSubscriberDesc":
            MessageLookupByLibrary.simpleMessage("اشترك وعرض منتجاتك معنا هنا"),
        "beep": MessageLookupByLibrary.simpleMessage("بيب"),
        "bestForCommercialAndMarketingBrokers":
            MessageLookupByLibrary.simpleMessage(
                "- أفضل للوسطاء التجارية والتسويق"),
        "bodyLabel": MessageLookupByLibrary.simpleMessage("الهيكل"),
        "bodyType": MessageLookupByLibrary.simpleMessage("نوع الهيكل"),
        "bodyTypeBus": MessageLookupByLibrary.simpleMessage("أتوبيس"),
        "bodyTypeCaravan": MessageLookupByLibrary.simpleMessage("كارافان"),
        "bodyTypeClassicCars":
            MessageLookupByLibrary.simpleMessage("سيارات كلاسيك"),
        "bodyTypeMpv":
            MessageLookupByLibrary.simpleMessage("سيارات عائلية (MPV)"),
        "bodyTypeSuperSport":
            MessageLookupByLibrary.simpleMessage("سوبر سبورت"),
        "bodyTypeTruck": MessageLookupByLibrary.simpleMessage("شاحنة"),
        "boostYourAutomotiveBusiness": MessageLookupByLibrary.simpleMessage(
            "تعزيز عملك السيارات!\n\nجميع الطرق تؤدي إلى \'داماروتا\'"),
        "brandInformation":
            MessageLookupByLibrary.simpleMessage("معلومات الماركة"),
        "browseAsGuest": MessageLookupByLibrary.simpleMessage("تصفح كزائر"),
        "browseAsGuestOnly":
            MessageLookupByLibrary.simpleMessage("تصفح كزائر فقط"),
        "browsingAsGuest":
            MessageLookupByLibrary.simpleMessage("أنت تتصفح كضيف"),
        "budgetLabel": MessageLookupByLibrary.simpleMessage("الميزانية"),
        "budgetPrice": MessageLookupByLibrary.simpleMessage("الميزانية"),
        "businessActivity":
            MessageLookupByLibrary.simpleMessage("النشاط التجاري"),
        "businessCity":
            MessageLookupByLibrary.simpleMessage("المدينة التجارية"),
        "businessCountries": MessageLookupByLibrary.simpleMessage("دول العمل"),
        "businessEmirate": MessageLookupByLibrary.simpleMessage("الإمارة"),
        "businessGate":
            MessageLookupByLibrary.simpleMessage("البوابة التجارية"),
        "businessMotorWorld":
            MessageLookupByLibrary.simpleMessage("عالم السيارات"),
        "businessSubscriber":
            MessageLookupByLibrary.simpleMessage("نوع المشترك"),
        "businessZone":
            MessageLookupByLibrary.simpleMessage("المنطقة التجارية"),
        "businessZoneMotor": MessageLookupByLibrary.simpleMessage("موتور"),
        "call": MessageLookupByLibrary.simpleMessage("اتصل"),
        "calld": MessageLookupByLibrary.simpleMessage("اتصل مباشرة"),
        "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
        "cancelAction": MessageLookupByLibrary.simpleMessage("إلغاء"),
        "cancelButton": MessageLookupByLibrary.simpleMessage("إلغاء"),
        "cantLaunchWhatsapp":
            MessageLookupByLibrary.simpleMessage("غير قادر على فتح واتساب"),
        "car1": MessageLookupByLibrary.simpleMessage("سيارة ١"),
        "car2": MessageLookupByLibrary.simpleMessage("سيارة ٢"),
        "carCondition": MessageLookupByLibrary.simpleMessage("حالة السيارة"),
        "carMake": MessageLookupByLibrary.simpleMessage("ماركة السيارة"),
        "carMakeOrigin":
            MessageLookupByLibrary.simpleMessage("بلد منشأ الماركة"),
        "carModel": MessageLookupByLibrary.simpleMessage("موديل السيارة"),
        "carTrim": MessageLookupByLibrary.simpleMessage("طراز السيارة"),
        "cashOnly": MessageLookupByLibrary.simpleMessage("نقدًا فقط"),
        "categoryComingSoonToast": MessageLookupByLibrary.simpleMessage(
            "هذه الفئة ستكون متاحة قريبًا"),
        "changePassword":
            MessageLookupByLibrary.simpleMessage("تغيير كلمة المرور"),
        "changePasswordButton":
            MessageLookupByLibrary.simpleMessage("تحديث كلمة المرور"),
        "changePasswordConfirmHint":
            MessageLookupByLibrary.simpleMessage("تأكيد كلمة المرور الجديدة"),
        "changePasswordCurrentEmpty":
            MessageLookupByLibrary.simpleMessage("أدخل كلمة مرورك الحالية"),
        "changePasswordCurrentHint":
            MessageLookupByLibrary.simpleMessage("كلمة المرور الحالية"),
        "changePasswordFailed": MessageLookupByLibrary.simpleMessage(
            "تعذر تحديث كلمة المرور. حاول مرة أخرى لاحقاً."),
        "changePasswordMismatch": MessageLookupByLibrary.simpleMessage(
            "كلمة المرور الجديدة وتأكيدها غير متطابقين."),
        "changePasswordNewEmpty":
            MessageLookupByLibrary.simpleMessage("أدخل كلمة مرور جديدة"),
        "changePasswordNewHint":
            MessageLookupByLibrary.simpleMessage("كلمة المرور الجديدة"),
        "changePasswordNoMatch":
            MessageLookupByLibrary.simpleMessage("كلمتا المرور غير متطابقتين"),
        "changePasswordStrong":
            MessageLookupByLibrary.simpleMessage("كلمة مرور قوية ✅"),
        "changePasswordTitle":
            MessageLookupByLibrary.simpleMessage("تغيير كلمة المرور"),
        "changePasswordUserNotFound": MessageLookupByLibrary.simpleMessage(
            "الحساب غير موجود. يرجى تسجيل الدخول مرة أخرى."),
        "changePasswordWeak":
            MessageLookupByLibrary.simpleMessage("كلمة مرور ضعيفة"),
        "changePasswordWeakIndicator":
            MessageLookupByLibrary.simpleMessage("كلمة مرور ضعيفة ❌"),
        "changePasswordWrongOldPassword": MessageLookupByLibrary.simpleMessage(
            "كلمة مرورك الحالية غير صحيحة. يرجى المحاولة مرة أخرى."),
        "chat": MessageLookupByLibrary.simpleMessage("المحادثة"),
        "chatLabel": MessageLookupByLibrary.simpleMessage("شات"),
        "chatTitle": MessageLookupByLibrary.simpleMessage("المحادثات"),
        "chats": MessageLookupByLibrary.simpleMessage("المحادثات"),
        "checkMyProfile": MessageLookupByLibrary.simpleMessage(
            "شاهد ملفي الشخصي على داماروتا:"),
        "checkOutThisStory": MessageLookupByLibrary.simpleMessage(
            "شاهد هذه القصة على داماروتا!"),
        "checkOutThisTrend": MessageLookupByLibrary.simpleMessage(
            "شاهد هذا الترند على داماروتا!"),
        "checkOutUserProfile": m1,
        "checkThisOffer": MessageLookupByLibrary.simpleMessage(
            "تحقق من هذا العرض المذهل على داماروتا:"),
        "checkThisPost": MessageLookupByLibrary.simpleMessage(
            "شاهد هذا المنشور على داماروتا"),
        "checkThisReel": MessageLookupByLibrary.simpleMessage(
            "شاهد هذا الرeel على داماروتا:"),
        "checkThisStory": MessageLookupByLibrary.simpleMessage(
            "شاهد هذه القصة على داماروتا:"),
        "checkYourConnection":
            MessageLookupByLibrary.simpleMessage("تحقق من اتصالك"),
        "chooseFromGallery":
            MessageLookupByLibrary.simpleMessage("اختر من المعرض"),
        "cityDeals": MessageLookupByLibrary.simpleMessage("مدينة الصفقات"),
        "cityExport": MessageLookupByLibrary.simpleMessage("مدينة التصدير"),
        "cityImport": MessageLookupByLibrary.simpleMessage("مدينة الاستيراد"),
        "cityIndustry": MessageLookupByLibrary.simpleMessage("مدينة الصناعة"),
        "cityInvestment":
            MessageLookupByLibrary.simpleMessage("مدينة الاستثمار"),
        "cityJobs": MessageLookupByLibrary.simpleMessage("مدينة الوظائف"),
        "cityMarketing": MessageLookupByLibrary.simpleMessage("مدينة التسويق"),
        "cityMotorLabel": MessageLookupByLibrary.simpleMessage("مدينة السيارة"),
        "cityProfessions": MessageLookupByLibrary.simpleMessage("مدينة المهن"),
        "cityRental": MessageLookupByLibrary.simpleMessage("مدينة الإيجار"),
        "cityServices": MessageLookupByLibrary.simpleMessage("مدينة الخدمات"),
        "cityTrade": MessageLookupByLibrary.simpleMessage("مدينة التجارة"),
        "clear": MessageLookupByLibrary.simpleMessage("مسح"),
        "clearFilters": MessageLookupByLibrary.simpleMessage("مسح الفلاتر"),
        "clearSort": MessageLookupByLibrary.simpleMessage("مسح"),
        "compare": MessageLookupByLibrary.simpleMessage("مقارنة"),
        "compareAgain": MessageLookupByLibrary.simpleMessage("مقارنة جديدة"),
        "compareCars": MessageLookupByLibrary.simpleMessage("مقارنة السيارات"),
        "compareLabel": MessageLookupByLibrary.simpleMessage("مقارنة"),
        "compareNow": MessageLookupByLibrary.simpleMessage("قارن الآن"),
        "comparisonResult":
            MessageLookupByLibrary.simpleMessage("نتيجة المقارنة"),
        "completeYourProfile":
            MessageLookupByLibrary.simpleMessage("أكمل ملفك الشخصي"),
        "conditionDamage": MessageLookupByLibrary.simpleMessage("متضرر"),
        "conditionMotor": MessageLookupByLibrary.simpleMessage("حالة السيارة"),
        "conditionNew": MessageLookupByLibrary.simpleMessage("جديد"),
        "conditionUsed": MessageLookupByLibrary.simpleMessage("مستعمل"),
        "confirm": MessageLookupByLibrary.simpleMessage("تأكيد"),
        "confirmAddToTurbo": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد أنك تريد إضافة هذا الإعلان إلى تربو؟"),
        "confirmButton": MessageLookupByLibrary.simpleMessage("تأكيد"),
        "confirmDeleteReel": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد من حذف هذا الترند؟"),
        "confirmDeleteStory": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد من حذف هذه القصة؟"),
        "confirmFeature": MessageLookupByLibrary.simpleMessage("تأكيد التمييز"),
        "confirmPassword":
            MessageLookupByLibrary.simpleMessage("تأكيد كلمة المرور"),
        "confirmUnfollowUser": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد من إلغاء متابعة هذا المستخدم؟"),
        "confirmation": MessageLookupByLibrary.simpleMessage("تأكيد"),
        "connectionErrorWithMessage": m2,
        "contact": MessageLookupByLibrary.simpleMessage("للتواصل"),
        "contactInformation":
            MessageLookupByLibrary.simpleMessage("معلومات الاتصال"),
        "contactSupport":
            MessageLookupByLibrary.simpleMessage("تواصل مع الدعم"),
        "contactSupportToChangePlan": MessageLookupByLibrary.simpleMessage(
            "لتغيير خطة اشتراكك، برجاء التواصل مع فريق الدعم الفني."),
        "contactUs": MessageLookupByLibrary.simpleMessage("اتصل بنا"),
        "conversionBody": MessageLookupByLibrary.simpleMessage("هيكل التحويل"),
        "copyLink": MessageLookupByLibrary.simpleMessage("نسخ الرابط"),
        "copyLinkButtonCopied":
            MessageLookupByLibrary.simpleMessage("تم النسخ"),
        "copyLinkButtonDefault":
            MessageLookupByLibrary.simpleMessage("نسخ الرابط"),
        "copyLinkInfoText": MessageLookupByLibrary.simpleMessage(
            "✅ الرابط يتضمن تفاصيل المنشور\n✅ يفتح التطبيق مباشرة\n✅ آمن للمشاركة في أي مكان"),
        "copyLinkSnackbarSuccess":
            MessageLookupByLibrary.simpleMessage("تم نسخ الرابط إلى الحافظة"),
        "copyLinkSubtitleCopied":
            MessageLookupByLibrary.simpleMessage("شارك هذا المنشور مع أي شخص"),
        "copyLinkSubtitleDefault":
            MessageLookupByLibrary.simpleMessage("اضغط على الزر لنسخ الرابط"),
        "copyLinkSubtitleGenerating": MessageLookupByLibrary.simpleMessage(
            "جاري إنشاء رابط آمن للمشاركة..."),
        "copyLinkTitleCopied":
            MessageLookupByLibrary.simpleMessage("تم نسخ الرابط!"),
        "copyLinkTitleDefault":
            MessageLookupByLibrary.simpleMessage("نسخ رابط المنشور"),
        "copyLinkTitleGenerating":
            MessageLookupByLibrary.simpleMessage("جاري إنشاء الرابط..."),
        "copyright": m3,
        "country": MessageLookupByLibrary.simpleMessage("الدولة"),
        "coverImageHint": MessageLookupByLibrary.simpleMessage(
            "سيقوم نظام الذكاء الاصطناعي لدينا بتعديل هذه الصورة تلقائيًا لتتناسب مع تصميم المنصة."),
        "coverImageTitle": MessageLookupByLibrary.simpleMessage("صورة الغلاف"),
        "coverageLabel": m4,
        "createAlert": MessageLookupByLibrary.simpleMessage("إنشاء تنبيه"),
        "createAlertDesc": MessageLookupByLibrary.simpleMessage(
            "احصل على تنبيه عند إضافة سيارة مطابقة"),
        "cropAdjustCoverPhoto":
            MessageLookupByLibrary.simpleMessage("ضبط صورة الغلاف"),
        "cropAdjustPhoto": MessageLookupByLibrary.simpleMessage("ضبط الصورة"),
        "cropAdjustProfilePhoto":
            MessageLookupByLibrary.simpleMessage("ضبط صورة الملف الشخصي"),
        "currentBid": MessageLookupByLibrary.simpleMessage("المزايدة الحالية"),
        "currentBidNumber":
            MessageLookupByLibrary.simpleMessage("رقم المزايدة الحالية"),
        "currentPrice": MessageLookupByLibrary.simpleMessage("السعر الحالي"),
        "cylinder": MessageLookupByLibrary.simpleMessage("الأسطوانات"),
        "dailyLabel": MessageLookupByLibrary.simpleMessage("يومي"),
        "dailyPrice": MessageLookupByLibrary.simpleMessage("السعر اليومي"),
        "dailyPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("رقم السعر اليومي"),
        "damage1": MessageLookupByLibrary.simpleMessage("الضرر 1"),
        "damage2": MessageLookupByLibrary.simpleMessage("الضرر 2"),
        "damaroctaBusinessCities":
            MessageLookupByLibrary.simpleMessage("مدن داماروتا التجارية:"),
        "damarota": MessageLookupByLibrary.simpleMessage("داماروتا"),
        "damarotaForm": MessageLookupByLibrary.simpleMessage("نموذج داماروتا"),
        "damarotaMotorBusiness":
            MessageLookupByLibrary.simpleMessage("مشروع داماروتا السيارات"),
        "damarotaProfile":
            MessageLookupByLibrary.simpleMessage("ملف تعريفي لداماروتا"),
        "darkMode": MessageLookupByLibrary.simpleMessage("الوضع الداكن"),
        "datePosting": MessageLookupByLibrary.simpleMessage("تاريخ النشر:"),
        "delete": MessageLookupByLibrary.simpleMessage("حذف"),
        "deleteAccount": MessageLookupByLibrary.simpleMessage("حذف الحساب"),
        "deleteMessageConfirm": MessageLookupByLibrary.simpleMessage(
            "هل أنت متأكد أنك تريد حذف هذه الرسالة؟"),
        "deleteMessageTitle":
            MessageLookupByLibrary.simpleMessage("حذف الرسالة"),
        "deleteReel": MessageLookupByLibrary.simpleMessage("حذف الترند"),
        "deleteStory": MessageLookupByLibrary.simpleMessage("حذف القصة"),
        "directCommunicationWithPotentialCustomers":
            MessageLookupByLibrary.simpleMessage(
                "- اتصال مباشر مع العملاء المحتملين"),
        "doors": MessageLookupByLibrary.simpleMessage("الأبواب"),
        "downloadApp":
            MessageLookupByLibrary.simpleMessage("حمّل تطبيق داماروتا الآن:"),
        "driveSystem": MessageLookupByLibrary.simpleMessage("نظام الدفع"),
        "easyToUseAdvancedTools": MessageLookupByLibrary.simpleMessage(
            "- أدوات متقدمة مبتكرة وسهلة الاستخدام"),
        "edit": MessageLookupByLibrary.simpleMessage("تعديل"),
        "editAbout": MessageLookupByLibrary.simpleMessage("تعديل النبذة"),
        "editPost": MessageLookupByLibrary.simpleMessage("تعديل المنشور"),
        "editProfile": MessageLookupByLibrary.simpleMessage("تعديل"),
        "editReel": MessageLookupByLibrary.simpleMessage("تعديل الترند"),
        "editSocialLinks":
            MessageLookupByLibrary.simpleMessage("تعديل روابط التواصل"),
        "editStory": MessageLookupByLibrary.simpleMessage("تعديل القصة"),
        "effectiveExcellenceFree":
            MessageLookupByLibrary.simpleMessage("التميز الفعال - مجاناً"),
        "elapsedDays": m5,
        "elapsedHours": m6,
        "elapsedJustNow": MessageLookupByLibrary.simpleMessage("الآن للتو"),
        "elapsedMinutes": m7,
        "elapsedOneDay": MessageLookupByLibrary.simpleMessage("منذ يوم"),
        "elapsedOneHour": MessageLookupByLibrary.simpleMessage("منذ ساعة"),
        "elapsedOneMinute": MessageLookupByLibrary.simpleMessage("منذ دقيقة"),
        "elapsedOneSecond": MessageLookupByLibrary.simpleMessage("منذ ثانية"),
        "elapsedSeconds": m8,
        "engineAspirated": MessageLookupByLibrary.simpleMessage("شحن المحرك"),
        "engineCapacity": MessageLookupByLibrary.simpleMessage("المحرك"),
        "enjoyInteractivePackageFeatures": MessageLookupByLibrary.simpleMessage(
            "- استمتع بميزات الباقة التفاعلية"),
        "enterMaxPrice": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال الحد الأقصى للسعر"),
        "enterPrice": MessageLookupByLibrary.simpleMessage("أدخل السعر"),
        "enterTitleHint": MessageLookupByLibrary.simpleMessage("أدخل العنوان"),
        "errFailedToLoadSavedPosts": MessageLookupByLibrary.simpleMessage(
            "فشل في تحميل المنشورات المحفوظة"),
        "errFeaturePostFailed":
            MessageLookupByLibrary.simpleMessage("فشل في تمييز المنشور"),
        "errFeaturingUnexpected":
            MessageLookupByLibrary.simpleMessage("حدث خطأ أثناء التمييز"),
        "errFetchPostsFailed": m9,
        "errNetworkError":
            MessageLookupByLibrary.simpleMessage("حدث خطأ في الشبكة"),
        "errNoTodayMotorsFound": MessageLookupByLibrary.simpleMessage(
            "لا توجد منشورات لسيارات اليوم."),
        "errNoTodayMotorsOffline": MessageLookupByLibrary.simpleMessage(
            "سيارات اليوم غير متاحة بدون اتصال بالإنترنت."),
        "errRefreshFailedGeneric":
            MessageLookupByLibrary.simpleMessage("فشل في تحديث المنشور"),
        "errRefreshOnce24h": MessageLookupByLibrary.simpleMessage(
            "يمكنك التحديث مرة واحدة فقط كل 24 ساعة"),
        "errUnexpectedOccurred":
            MessageLookupByLibrary.simpleMessage("حدث خطأ غير متوقع"),
        "errUnexpectedWithDetail": m10,
        "errorSharing": MessageLookupByLibrary.simpleMessage("خطأ في المشاركة"),
        "errorWithMessage": m11,
        "exploreBusinessCitiesInOurCommunityDamarota":
            MessageLookupByLibrary.simpleMessage(
                "استكشف مدن الأعمال في مجتمعنا داماروتا"),
        "exploreMotorWorldDamarota": MessageLookupByLibrary.simpleMessage(
            "استكشف عالم السيارات في مجتمع دماروتا"),
        "exportPrice": MessageLookupByLibrary.simpleMessage("سعر التصدير"),
        "exportPriceNumber":
            MessageLookupByLibrary.simpleMessage("رقم سعر التصدير"),
        "exportPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("رقم سعر التصدير"),
        "exportToSelectCountries":
            MessageLookupByLibrary.simpleMessage("التصدير إلى (اختر الدول)"),
        "exportToSelectCountriesLabel":
            MessageLookupByLibrary.simpleMessage("التصدير إلى (اختر الدول)"),
        "extColor": MessageLookupByLibrary.simpleMessage("اللون الخارجي"),
        "exteriorColor": MessageLookupByLibrary.simpleMessage("لون الخارج"),
        "facebook": MessageLookupByLibrary.simpleMessage("فيسبوك"),
        "failedToAddPostToSold": MessageLookupByLibrary.simpleMessage(
            "فشل إضافة هذا المنشور للمباع"),
        "failedToAddToTurbo":
            MessageLookupByLibrary.simpleMessage("فشل إضافة الإعلان إلى تربو."),
        "failedToCaptureReceipt":
            MessageLookupByLibrary.simpleMessage("فشل التقاط الإيصال"),
        "failedToCreateAlert":
            MessageLookupByLibrary.simpleMessage("فشل إنشاء التنبيه"),
        "failedToLoadChats":
            MessageLookupByLibrary.simpleMessage("فشل تحميل المحادثات"),
        "failedToLoadMessages":
            MessageLookupByLibrary.simpleMessage("فشل تحميل الرسائل"),
        "failedToLoadPost": MessageLookupByLibrary.simpleMessage(
            "تعذر تحميل هذا المنشور، برجاء المحاولة مرة أخرى"),
        "failedToLoadSoldPosts": MessageLookupByLibrary.simpleMessage(
            "فشل في تحميل الإعلانات المباعة"),
        "failedToMoveToSold": MessageLookupByLibrary.simpleMessage(
            "فشل في نقل الإعلان إلى المباعة"),
        "failedToRestoreFromSold": MessageLookupByLibrary.simpleMessage(
            "فشل في استرجاع الإعلان من المباعة"),
        "failedToShareReceiptPdf":
            MessageLookupByLibrary.simpleMessage("فشل مشاركة ملف PDF للإيصال"),
        "featureComingSoon":
            MessageLookupByLibrary.simpleMessage("هذه الميزة قريباً!"),
        "featureOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "يمكنك التمييز مرة واحدة فقط كل 24 ساعة"),
        "featurePostTitle":
            MessageLookupByLibrary.simpleMessage("تمييز المنشور"),
        "featureThisPost24Hours": MessageLookupByLibrary.simpleMessage(
            "هل تريد تمييز هذا المنشور لمدة 24 ساعة؟"),
        "featuredBadge": MessageLookupByLibrary.simpleMessage("مميز"),
        "fetchCategoryFailed":
            MessageLookupByLibrary.simpleMessage("فشل في جلب الفئة"),
        "fieldTitleLabel": MessageLookupByLibrary.simpleMessage("العنوان"),
        "filterLabel": MessageLookupByLibrary.simpleMessage("تصفية"),
        "filteredLabel": m12,
        "flashNoLongerAvailable":
            MessageLookupByLibrary.simpleMessage("هذا الفلاش لم يعد متاحًا"),
        "flashs": MessageLookupByLibrary.simpleMessage("فلاش"),
        "follow": MessageLookupByLibrary.simpleMessage("متابعة"),
        "followBack": MessageLookupByLibrary.simpleMessage("متابعة"),
        "followerCountLabel": MessageLookupByLibrary.simpleMessage("متابع"),
        "followerProfile": MessageLookupByLibrary.simpleMessage("ملف المتابع"),
        "followers": MessageLookupByLibrary.simpleMessage("المتابعون"),
        "followersTab": MessageLookupByLibrary.simpleMessage("متابعون"),
        "followersWithCount": m13,
        "following": MessageLookupByLibrary.simpleMessage("أتابعهم"),
        "followingTab": MessageLookupByLibrary.simpleMessage("متابَعون"),
        "footerActivateReceiptFirst": MessageLookupByLibrary.simpleMessage(
            "يجب عليك تفعيل الإيصال أولاً."),
        "footerCannotModifyContract": MessageLookupByLibrary.simpleMessage(
            "لا يمكنك تعديل العقد لأنه تم تقديمه أو الموافقة عليه مسبقاً."),
        "footerCannotModifyReceipt": MessageLookupByLibrary.simpleMessage(
            "لا يمكنك تعديل الإيصال لأنه تم تقديمه أو الموافقة عليه مسبقاً."),
        "footerContract": MessageLookupByLibrary.simpleMessage("العقد"),
        "footerIdCopy": MessageLookupByLibrary.simpleMessage("صورة الهوية"),
        "footerNotAllowedUploadContract": MessageLookupByLibrary.simpleMessage(
            "غير مسموح لك برفع صورة العقد."),
        "footerNotAllowedUploadIDCopy": MessageLookupByLibrary.simpleMessage(
            "غير مسموح لك برفع صورة الهوية."),
        "footerNotAllowedUploadReceipt": MessageLookupByLibrary.simpleMessage(
            "غير مسموح لك برفع صورة الإيصال."),
        "footerNotAllowedUploadTradeLicense":
            MessageLookupByLibrary.simpleMessage(
                "غير مسموح لك برفع الرخصة التجارية."),
        "footerReceipt": MessageLookupByLibrary.simpleMessage("الإيصال"),
        "footerSubscriptionCopy":
            MessageLookupByLibrary.simpleMessage("نسخة الاشتراك"),
        "footerTradeLicense":
            MessageLookupByLibrary.simpleMessage("الرخصة التجارية"),
        "footerVerification": MessageLookupByLibrary.simpleMessage("التحقق"),
        "footerWaitingApproval":
            MessageLookupByLibrary.simpleMessage("في انتظار الموافقة"),
        "forInquiriesDirectContact": MessageLookupByLibrary.simpleMessage(
            "للاستفسارات الاتصال المباشر:"),
        "forSeriousIndividualOwners":
            MessageLookupByLibrary.simpleMessage("- للأفراد المهتمين بشكل جاد"),
        "forgetPassword":
            MessageLookupByLibrary.simpleMessage("نسيت كلمة المرور"),
        "friends": MessageLookupByLibrary.simpleMessage("الأصدقاء"),
        "friendsTab": MessageLookupByLibrary.simpleMessage("أصدقاء"),
        "fromLabel": MessageLookupByLibrary.simpleMessage("من"),
        "fromYearLessOrEqualToYear": MessageLookupByLibrary.simpleMessage(
            "يجب أن تكون سنة البداية أقل من أو تساوي سنة النهاية."),
        "fromYearMustBeBetween": m14,
        "fromYourProfile": m15,
        "fuel": MessageLookupByLibrary.simpleMessage("الوقود"),
        "getAllInteractivePackageFeatures":
            MessageLookupByLibrary.simpleMessage("- الميزات التفاعلية بالكامل"),
        "getStarted": MessageLookupByLibrary.simpleMessage("ابدأ"),
        "go": MessageLookupByLibrary.simpleMessage("انطلق"),
        "goToProfile":
            MessageLookupByLibrary.simpleMessage("الذهاب إلى الملف الشخصي"),
        "grid": MessageLookupByLibrary.simpleMessage("عرض شبكي"),
        "haveOurCommunityAtYourFingertipsWithDamarotaAppAvailableForFreeOnAndroidAndApple":
            MessageLookupByLibrary.simpleMessage(
                "اكتشف مجتمعنا داماروتا في جيبك مع تطبيق داماروتا.\nمتاح مجانًا على Android و iOS."),
        "hayakom": MessageLookupByLibrary.simpleMessage(
            "حَيَّاكُم في عالم السيارات | Hayakom In Motor World"),
        "hello": MessageLookupByLibrary.simpleMessage("مرحبا"),
        "heyPleaseVisitMyProfile":
            MessageLookupByLibrary.simpleMessage("مرحباً! زُر ملفي الشخصي"),
        "hideDetails": MessageLookupByLibrary.simpleMessage("إخفاء التفاصيل"),
        "highToLow": MessageLookupByLibrary.simpleMessage("من الأعلى للأقل"),
        "highlightsInformation":
            MessageLookupByLibrary.simpleMessage("معلومات النقاط البارزة"),
        "highlightsInformationLabel":
            MessageLookupByLibrary.simpleMessage("معلومات إضافية"),
        "idealForTradersWithMobileOrFixedLocations":
            MessageLookupByLibrary.simpleMessage(
                "- مثالي للتجار بالموبايل أو المواقع الثابتة"),
        "ifYouHaveAnyQuestionsAboutOurPrivacyPracticesFeelFreeToContactUsThroughTheSupportSectionInTheApp":
            MessageLookupByLibrary.simpleMessage(
                "إذا كان لديك أي أسئلة حول ممارساتنا الخصوصية، يرجى الاتصال بنا من خلال قسم الدعم في التطبيق."),
        "imageTooLargeError": MessageLookupByLibrary.simpleMessage(
            "الصورة كبيرة جدًا. يرجى اختيار صورة أصغر من 10 ميجابايت"),
        "imagesMin3":
            MessageLookupByLibrary.simpleMessage("الصور (3 كحد أدنى)"),
        "instagram": MessageLookupByLibrary.simpleMessage("إنستغرام"),
        "intColor": MessageLookupByLibrary.simpleMessage("اللون الداخلي"),
        "integratedBusinessSolutionsPackageAnnualCoFounderPartnerMembership":
            MessageLookupByLibrary.simpleMessage(
                "- باقة الحلول التجارية المتكاملة – غير محدودة"),
        "integratedSolution1AEDUnlimited": MessageLookupByLibrary.simpleMessage(
            " درهم واحد درهم واحد لا محدود"),
        "interiorColor": MessageLookupByLibrary.simpleMessage("لون المقصورة"),
        "invalidNumber": MessageLookupByLibrary.simpleMessage("رقم غير صالح"),
        "invalidWhatsAppNumberMsg":
            MessageLookupByLibrary.simpleMessage("رقم واتساب غير صحيح"),
        "iphone": MessageLookupByLibrary.simpleMessage("آيفون"),
        "keys": MessageLookupByLibrary.simpleMessage("المفاتيح"),
        "kiloMetres": MessageLookupByLibrary.simpleMessage("الكيلومترات:"),
        "kilometresMiles":
            MessageLookupByLibrary.simpleMessage("كيلومترات / أميال"),
        "labelBeeps": MessageLookupByLibrary.simpleMessage("البيب"),
        "labelCalls": MessageLookupByLibrary.simpleMessage("المكالمات"),
        "labelFollowerOfFollowing":
            MessageLookupByLibrary.simpleMessage("متابعو المتابَعين"),
        "labelFollowers": MessageLookupByLibrary.simpleMessage("المتابعون"),
        "labelLikes": MessageLookupByLibrary.simpleMessage("الإعجابات"),
        "labelPosts": MessageLookupByLibrary.simpleMessage("المنشورات"),
        "labelRatings": MessageLookupByLibrary.simpleMessage("التقييمات"),
        "labelReports": MessageLookupByLibrary.simpleMessage("الإبلاغات"),
        "labelSaves": MessageLookupByLibrary.simpleMessage("المحفوظات"),
        "labelSends": MessageLookupByLibrary.simpleMessage("الإرسال"),
        "labelShares": MessageLookupByLibrary.simpleMessage("المشاركات"),
        "labelSubscribers": MessageLookupByLibrary.simpleMessage("المشتركون"),
        "labelTurbos": MessageLookupByLibrary.simpleMessage("التيربو"),
        "labelViews": MessageLookupByLibrary.simpleMessage("المشاهدات"),
        "labelVisitors": MessageLookupByLibrary.simpleMessage("الزوار"),
        "letsGoButton": MessageLookupByLibrary.simpleMessage("هيا بنا"),
        "like": MessageLookupByLibrary.simpleMessage("إعجاب"),
        "link": MessageLookupByLibrary.simpleMessage("الرابط"),
        "listeningSpeakNow":
            MessageLookupByLibrary.simpleMessage("جاري الاستماع... تحدث الآن"),
        "litters": MessageLookupByLibrary.simpleMessage("اللترات"),
        "loadingDots": MessageLookupByLibrary.simpleMessage("جاري التحميل..."),
        "locationAbuDhabi": MessageLookupByLibrary.simpleMessage("أبوظبي"),
        "locationAjman": MessageLookupByLibrary.simpleMessage("عجمان"),
        "locationAlAin": MessageLookupByLibrary.simpleMessage("العين"),
        "locationDubai": MessageLookupByLibrary.simpleMessage("دبي"),
        "locationFeaturePending": MessageLookupByLibrary.simpleMessage(
            "مشاركة الموقع تحتاج تفعيل من الباك اند"),
        "locationFujairah": MessageLookupByLibrary.simpleMessage("الفجيرة"),
        "locationMaps":
            MessageLookupByLibrary.simpleMessage("الموقع على الخريطة"),
        "locationMotor": MessageLookupByLibrary.simpleMessage("موقع السيارات"),
        "locationMotorLabel":
            MessageLookupByLibrary.simpleMessage("موقع السيارة"),
        "locationRAK": MessageLookupByLibrary.simpleMessage("رأس الخيمة"),
        "locationSavedSuccess":
            MessageLookupByLibrary.simpleMessage("تم أخذ الموقع بنجاح"),
        "locationShared":
            MessageLookupByLibrary.simpleMessage("موقع تمت مشاركته"),
        "locationSharjah": MessageLookupByLibrary.simpleMessage("الشارقة"),
        "locationUAQ": MessageLookupByLibrary.simpleMessage("أم القيوين"),
        "logIn": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
        "logOut": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
        "loginAMember": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
        "loginNowOrBecomeMember": MessageLookupByLibrary.simpleMessage(
            "سجّل الدخول الآن أو كن عضواً"),
        "loginRequiredMessage": MessageLookupByLibrary.simpleMessage(
            "للاستفادة من خدمات دماروتا وطلب المساعدة، يجب إنشاء حساب لدينا."),
        "logout": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
        "lossType": MessageLookupByLibrary.simpleMessage("نوع الخسارة"),
        "lowToHigh": MessageLookupByLibrary.simpleMessage("من الأقل للأعلى"),
        "manageProfileFromSettings": MessageLookupByLibrary.simpleMessage(
            "يمكنك إدارة ملفك من الإعدادات"),
        "mawatr": MessageLookupByLibrary.simpleMessage("مواتر"),
        "maxImagesHint":
            MessageLookupByLibrary.simpleMessage("يمكنك رفع حتى 10 صور."),
        "maxImagesLimit":
            MessageLookupByLibrary.simpleMessage("يمكنك اختيار حتى 10 صور"),
        "maxPrice": MessageLookupByLibrary.simpleMessage("الحد الأقصى للسعر"),
        "maxPriceAed":
            MessageLookupByLibrary.simpleMessage("الحد الأقصى للسعر (درهم)"),
        "microphonePermissionRequired": MessageLookupByLibrary.simpleMessage(
            "يجب السماح بالوصول إلى الميكروفون"),
        "mileage": MessageLookupByLibrary.simpleMessage("المسافة"),
        "minImagesNote": MessageLookupByLibrary.simpleMessage(
            "الحد الأدنى صورتان إجمالاً، بما في ذلك الصورة الرئيسية"),
        "minPrice": MessageLookupByLibrary.simpleMessage("الحد الأدنى للسعر"),
        "missingFieldsWithList": m16,
        "modelYear": MessageLookupByLibrary.simpleMessage("سنة الموديل"),
        "month": MessageLookupByLibrary.simpleMessage("الشهر"),
        "monthlyPrice": MessageLookupByLibrary.simpleMessage("السعر الشهري"),
        "monthlyPriceLabel":
            MessageLookupByLibrary.simpleMessage("السعر الشهري"),
        "monthlyPriceNumber":
            MessageLookupByLibrary.simpleMessage("رقم السعر الشهري"),
        "monthlyPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("رقم السعر الشهري"),
        "monthlySuffix": m17,
        "motor": MessageLookupByLibrary.simpleMessage("موتر"),
        "motorWorld": MessageLookupByLibrary.simpleMessage("عالم السيارات"),
        "mustBeGreaterOrEqual": m18,
        "mustBeLessOrEqual": m19,
        "mustEnterField": m20,
        "nameOfImage": MessageLookupByLibrary.simpleMessage("اسم الصورة"),
        "negotiation": MessageLookupByLibrary.simpleMessage("قابل للتفاوض"),
        "newToOld": MessageLookupByLibrary.simpleMessage("من الأحدث للأقدم"),
        "next": MessageLookupByLibrary.simpleMessage("التالي"),
        "noAboutTextProvided":
            MessageLookupByLibrary.simpleMessage("لم يتم تقديم نبذة."),
        "noCarMakesAvailable": MessageLookupByLibrary.simpleMessage(
            "لا توجد ماركات سيارات متاحة."),
        "noCarModelsAvailable":
            MessageLookupByLibrary.simpleMessage("لا توجد موديلات متاحة."),
        "noCarTrimsAvailable":
            MessageLookupByLibrary.simpleMessage("لا توجد طرز متاحة."),
        "noConversationsYet":
            MessageLookupByLibrary.simpleMessage("لا يوجد محادثات"),
        "noData": MessageLookupByLibrary.simpleMessage("لا توجد بيانات"),
        "noDataAvailable":
            MessageLookupByLibrary.simpleMessage("لا توجد بيانات"),
        "noFlashsFound": MessageLookupByLibrary.simpleMessage("لا يوجد فلاش"),
        "noFollowersFound":
            MessageLookupByLibrary.simpleMessage("لا يوجد متابعون"),
        "noFollowingFound":
            MessageLookupByLibrary.simpleMessage("لا يوجد متابَعون"),
        "noFriendsFound":
            MessageLookupByLibrary.simpleMessage("لا يوجد أصدقاء"),
        "noMotorsAvailableToday":
            MessageLookupByLibrary.simpleMessage("لا توجد سيارات متاحة اليوم"),
        "noNeedForIntermediariesToBoostYourAdVisibility":
            MessageLookupByLibrary.simpleMessage(
                "- لا حاجة لوسطاء لتعزيز ظهور إعلانك"),
        "noNotificationsYet":
            MessageLookupByLibrary.simpleMessage("لا يوجد اشعارات حتى الان"),
        "noPostsAvailable":
            MessageLookupByLibrary.simpleMessage("لا توجد منشورات"),
        "noPostsFound": MessageLookupByLibrary.simpleMessage("لا توجد منشورات"),
        "noPostsFoundTurbo":
            MessageLookupByLibrary.simpleMessage("لا توجد إعلانات"),
        "noReelsAvailable":
            MessageLookupByLibrary.simpleMessage("لا توجد ترندز."),
        "noResultsFound": MessageLookupByLibrary.simpleMessage("لا توجد نتائج"),
        "noResultsToShow":
            MessageLookupByLibrary.simpleMessage("لا توجد نتائج لعرضها"),
        "noSavedPostsFound":
            MessageLookupByLibrary.simpleMessage("لا توجد منشورات محفوظة"),
        "noSocialLinksProvided": MessageLookupByLibrary.simpleMessage(
            "لم تتم إضافة روابط تواصل بعد"),
        "noSoldPostsFound":
            MessageLookupByLibrary.simpleMessage("لا توجد منشورات مباعة"),
        "noStoriesYet":
            MessageLookupByLibrary.simpleMessage("لا توجد قصص بعد."),
        "noTodayMotorsFound":
            MessageLookupByLibrary.simpleMessage("لا توجد تيربو اليوم"),
        "noUnreadNotifications":
            MessageLookupByLibrary.simpleMessage("لا يوجد اشعارات غير مقروءة"),
        "nonCashAddPrice": MessageLookupByLibrary.simpleMessage("أضف السعر"),
        "nonCashAskUs": MessageLookupByLibrary.simpleMessage("اسألنا"),
        "notAvailable": MessageLookupByLibrary.simpleMessage("غير متاح"),
        "notNegotiation":
            MessageLookupByLibrary.simpleMessage("غير قابل للتفاوض"),
        "notification": MessageLookupByLibrary.simpleMessage("إشعارات"),
        "notifications": MessageLookupByLibrary.simpleMessage("الإشعارات"),
        "notificationsWillAppearHere":
            MessageLookupByLibrary.simpleMessage("الاشعارات ستظهر هنا"),
        "number": MessageLookupByLibrary.simpleMessage("الرقم"),
        "offerPrice": MessageLookupByLibrary.simpleMessage("سعر العرض"),
        "offline": MessageLookupByLibrary.simpleMessage("غير متصل"),
        "oldToNew": MessageLookupByLibrary.simpleMessage("من الأقدم للأحدث"),
        "oneAEDPerDayForAYear":
            MessageLookupByLibrary.simpleMessage("- 1 درهم يوميا لسنة واحدة"),
        "onlineNow": MessageLookupByLibrary.simpleMessage("متصل الآن"),
        "openWhatsapp": MessageLookupByLibrary.simpleMessage("افتح واتساب"),
        "optional": MessageLookupByLibrary.simpleMessage("اختياري"),
        "ourDigitalHubSpecializesInAutomotiveBusinessInTheGulfAndMiddleEast":
            MessageLookupByLibrary.simpleMessage(
                "مركزنا الرقمي يتخصص في عمل السيارات في الخليج والشرق الأوسط, بدءا من دبي المنافسة وعبر الإمارة العربية المتحدة."),
        "ourPlatformConnectsVisitorsAndPotentialCustomersWithIndividualSubscribersAndBusinesses":
            MessageLookupByLibrary.simpleMessage(
                "منصتنا تربط الزوار والعملاء المحتملين بالمشتركين الفرديين والشركات, مما يمكنهم من شراء وبيع بسهولة وبحث متقدم وموجه."),
        "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
        "paymentMethod": MessageLookupByLibrary.simpleMessage("طريقة الدفع"),
        "paymentMethodBankLoan":
            MessageLookupByLibrary.simpleMessage("قرض بنكي"),
        "paymentMethodBankTransfer":
            MessageLookupByLibrary.simpleMessage("تحويل بنكي"),
        "paymentMethodCash": MessageLookupByLibrary.simpleMessage("دفع نقدي"),
        "paymentMethodCashAndBankLoan":
            MessageLookupByLibrary.simpleMessage("دفع نقدي وقرض بنكي"),
        "paymentMethodPersonalCheques":
            MessageLookupByLibrary.simpleMessage("شيكات شخصية"),
        "perfectForShowroomsAuctionsAndCompanies":
            MessageLookupByLibrary.simpleMessage(
                "- مثالي للمعارض, المزادات, والشركات"),
        "phone": MessageLookupByLibrary.simpleMessage("الهاتف"),
        "phoneAuthCodeExpiredResend": MessageLookupByLibrary.simpleMessage(
            "انتهت صلاحية الكود. يمكنك إعادة الإرسال الآن"),
        "phoneAuthCodeIncorrect":
            MessageLookupByLibrary.simpleMessage("الكود غير صحيح"),
        "phoneAuthCompleteVerificationFirst":
            MessageLookupByLibrary.simpleMessage("يرجى إكمال التحقق أولاً"),
        "phoneAuthEnterYourEmail":
            MessageLookupByLibrary.simpleMessage("أدخل بريدك الإلكتروني"),
        "phoneAuthFailedToSendOtp": MessageLookupByLibrary.simpleMessage(
            "فشل إرسال الرمز. يرجى المحاولة مرة أخرى"),
        "phoneAuthInvalidOtpTryAgain": MessageLookupByLibrary.simpleMessage(
            "رمز خاطئ. يرجى المحاولة مرة أخرى"),
        "phoneAuthMaxAttemptsExceeded": MessageLookupByLibrary.simpleMessage(
            "لقد تجاوزت الحد الأقصى لمحاولات التحقق. يرجى الانتظار دقيقة واحدة."),
        "phoneAuthOtpSent":
            MessageLookupByLibrary.simpleMessage("تم إرسال رمز التحقق"),
        "phoneAuthOtpSentToEmail":
            MessageLookupByLibrary.simpleMessage("تم إرسال الرمز إلى بريدك"),
        "phoneAuthOtpVerifiedSuccess":
            MessageLookupByLibrary.simpleMessage("تم التحقق بنجاح"),
        "phoneAuthPhoneNumber":
            MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
        "phoneAuthPleaseEnterEmail":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال بريدك الإلكتروني"),
        "phoneAuthPleaseEnterValidPhone":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال رقم هاتف صحيح"),
        "phoneAuthPleaseEnterValidWhatsPhone":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال رقم واتساب صحيح"),
        "phoneAuthPleaseSendOtpFirst":
            MessageLookupByLibrary.simpleMessage("يرجى إرسال رمز التحقق أولاً"),
        "phoneAuthResendInSeconds": m21,
        "phoneAuthResendOtp":
            MessageLookupByLibrary.simpleMessage("إعادة إرسال الرمز"),
        "phoneAuthSendOtp": MessageLookupByLibrary.simpleMessage("إرسال الرمز"),
        "phoneNumber": MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
        "platformCommunityTitle":
            MessageLookupByLibrary.simpleMessage("مجتمع المنصة"),
        "platformName":
            MessageLookupByLibrary.simpleMessage("المنصة (مثل: Facebook)"),
        "pleaseAddAboutBeforePosting": MessageLookupByLibrary.simpleMessage(
            "يرجى إضافة معلومات النبذة قبل النشر. سيتم توجيهك إلى صفحة الملف الشخصي."),
        "pleaseEnterAmount":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال المبلغ"),
        "pleaseEnterCurrentBidAmount": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال مبلغ المزايدة الحالية"),
        "pleaseEnterExportPrice":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال سعر التصدير"),
        "pleaseEnterMonthlyPrice":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال السعر الشهري"),
        "pleaseEnterNumericYears":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال قيم سنوات رقمية."),
        "pleaseEnterSellingPrice":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال سعر البيع"),
        "pleaseEnterValidExportPrice":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال سعر تصدير صحيح"),
        "pleaseEnterValidPrice":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال سعر صحيح"),
        "pleaseEnterYourPassword":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال كلمة المرور"),
        "pleaseFillAllFields":
            MessageLookupByLibrary.simpleMessage("يرجى تعبئة جميع الحقول."),
        "pleaseSelectAtLeastOneCategory": MessageLookupByLibrary.simpleMessage(
            "الرجاء اختيار فئة واحدة على الأقل"),
        "pleaseSelectAtLeastOneMotorWorld":
            MessageLookupByLibrary.simpleMessage(
                "يرجى اختيار عالم سيارات واحد على الأقل"),
        "pleaseSelectAtLeastOneOption": MessageLookupByLibrary.simpleMessage(
            "الرجاء اختيار خيار واحد على الأقل"),
        "pleaseSelectBusinessCity": MessageLookupByLibrary.simpleMessage(
            "يرجى اختيار المدينة التجارية"),
        "pleaseSelectBusinessGate": MessageLookupByLibrary.simpleMessage(
            "يرجى اختيار البوابة التجارية"),
        "pleaseSelectCarModel":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار موديل السيارة"),
        "pleaseSelectCarTrim":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار طراز السيارة"),
        "pleaseSelectCity":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار مدينة"),
        "pleaseSelectFuelType":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار نوع الوقود"),
        "pleaseSelectModelYear":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار سنة الموديل"),
        "postAddedSuccessfully":
            MessageLookupByLibrary.simpleMessage("تم إضافة المنشور بنجاح"),
        "postAddedToSoldSuccess": MessageLookupByLibrary.simpleMessage(
            "تم إضافة المنشور للمباع بنجاح!"),
        "postAds": MessageLookupByLibrary.simpleMessage("إعلانات المنشور"),
        "postAdsWithUnlimitedPermissions": MessageLookupByLibrary.simpleMessage(
            "- انشر إعلانات بصلاحيات لا محدودة"),
        "postAlertEdit": MessageLookupByLibrary.simpleMessage("تعديل"),
        "postAlertEditYourPost":
            MessageLookupByLibrary.simpleMessage("تعديل منشورك"),
        "postAlertFeature": MessageLookupByLibrary.simpleMessage("تمييز"),
        "postAlertFeatureOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "يمكنك التمييز مرة واحدة فقط كل 24 ساعة"),
        "postAlertFeatureYourPost":
            MessageLookupByLibrary.simpleMessage("ميّز منشورك"),
        "postAlertPostAlreadyFeatured":
            MessageLookupByLibrary.simpleMessage("المنشور مميز مسبقاً"),
        "postAlertRefresh": MessageLookupByLibrary.simpleMessage("تحديث"),
        "postAlertRefreshOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "يمكنك التحديث مرة واحدة فقط كل 24 ساعة"),
        "postAlertRefreshYourPost":
            MessageLookupByLibrary.simpleMessage("تحديث منشورك"),
        "postAlertSoldActionWillDelete":
            MessageLookupByLibrary.simpleMessage("هذا الإجراء سيحذف المنشور"),
        "postAlertSoldDeletePost":
            MessageLookupByLibrary.simpleMessage("مباع (حذف المنشور)"),
        "postAlreadyFeatured":
            MessageLookupByLibrary.simpleMessage("الإعلان مميز بالفعل"),
        "postAlreadyInTurbo": MessageLookupByLibrary.simpleMessage(
            "هذا الإعلان موجود بالفعل في تربو ولم تنتهِ مدته بعد."),
        "postNotEligibleForTurbo": MessageLookupByLibrary.simpleMessage(
            "لم يتم العثور على الإعلان أو أنه غير مؤهل لتربو."),
        "postRemovedFromSoldSuccess": MessageLookupByLibrary.simpleMessage(
            "تم استرجاع الإعلان من المباعة بنجاح!"),
        "postTypeLabel": MessageLookupByLibrary.simpleMessage("نوع المنشور"),
        "postUnlimitedAds":
            MessageLookupByLibrary.simpleMessage("- انشر إعلانات لا محدودة"),
        "postUpdatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("تم تحديث المنشور بنجاح"),
        "postsTab": MessageLookupByLibrary.simpleMessage("منشورات"),
        "preferredSize": MessageLookupByLibrary.simpleMessage(
            "الحجم المفضل: 1200 × 800 بكسل (أفقي)"),
        "price": MessageLookupByLibrary.simpleMessage("السعر:"),
        "priceEvaluation": MessageLookupByLibrary.simpleMessage("تقييم السعر"),
        "priceInformation":
            MessageLookupByLibrary.simpleMessage("معلومات السعر"),
        "priceLocation": MessageLookupByLibrary.simpleMessage("السعر والموقع"),
        "priceOnRequest":
            MessageLookupByLibrary.simpleMessage("السعر عند الطلب"),
        "priceOptionAsking": MessageLookupByLibrary.simpleMessage("عند الطلب"),
        "priceOptionTyping":
            MessageLookupByLibrary.simpleMessage("جارٍ الكتابة..."),
        "pricePlaceholder":
            MessageLookupByLibrary.simpleMessage("مثال: 150000"),
        "priceRequired": MessageLookupByLibrary.simpleMessage("مطلوب"),
        "primaryDamages":
            MessageLookupByLibrary.simpleMessage("الأضرار الأساسية"),
        "privacy": MessageLookupByLibrary.simpleMessage("الخصوصية"),
        "professionalReachFree":
            MessageLookupByLibrary.simpleMessage("الوصول الاحترافي - مجاناً"),
        "profileAge": MessageLookupByLibrary.simpleMessage("العمر"),
        "profileArabicFirstName":
            MessageLookupByLibrary.simpleMessage("الاسم الأول بالعربية"),
        "profileArabicLastName":
            MessageLookupByLibrary.simpleMessage("اسم العائلة بالعربية"),
        "profileBusinessCountry":
            MessageLookupByLibrary.simpleMessage("الدولة التجارية"),
        "profileBusinessZone":
            MessageLookupByLibrary.simpleMessage("المنطقة التجارية"),
        "profileCantRemoveIDCopy": MessageLookupByLibrary.simpleMessage(
            "لا يمكن إزالة صورة الهوية دون رفع بديل"),
        "profileCantRemoveImageWithoutReplacement": m22,
        "profileCantRemoveTradeLicense": MessageLookupByLibrary.simpleMessage(
            "لا يمكن إزالة الرخصة التجارية دون رفع بديل"),
        "profileCityLife": MessageLookupByLibrary.simpleMessage("المدينة"),
        "profileContinue": MessageLookupByLibrary.simpleMessage("متابعة"),
        "profileCountryLife":
            MessageLookupByLibrary.simpleMessage("دولة الإقامة"),
        "profileCoverPhoto":
            MessageLookupByLibrary.simpleMessage("صورة الغلاف"),
        "profileEnFirstName":
            MessageLookupByLibrary.simpleMessage("الاسم الأول بالإنجليزية"),
        "profileEnLastName":
            MessageLookupByLibrary.simpleMessage("اسم العائلة بالإنجليزية"),
        "profileEnglishFirstNameCapital": MessageLookupByLibrary.simpleMessage(
            "يجب أن يبدأ الاسم الأول بالإنجليزية بحرف كبير"),
        "profileEnglishLastNameCapital": MessageLookupByLibrary.simpleMessage(
            "يجب أن يبدأ اسم العائلة بالإنجليزية بحرف كبير"),
        "profileFirstNameCapital": MessageLookupByLibrary.simpleMessage(
            "يجب أن يبدأ الاسم الأول بحرف كبير"),
        "profileGender": MessageLookupByLibrary.simpleMessage("الجنس"),
        "profileGetMyLocation":
            MessageLookupByLibrary.simpleMessage("الحصول على موقعي"),
        "profileGmailAccount":
            MessageLookupByLibrary.simpleMessage("حساب Gmail"),
        "profileLastNameCapital": MessageLookupByLibrary.simpleMessage(
            "يجب أن يبدأ اسم العائلة بحرف كبير"),
        "profileLocationSavedSuccess":
            MessageLookupByLibrary.simpleMessage("تم أخذ الموقع بنجاح"),
        "profileLogoPhoto":
            MessageLookupByLibrary.simpleMessage("صورة الملف الشخصي"),
        "profileMobileNumber":
            MessageLookupByLibrary.simpleMessage("رقم الجوال"),
        "profileMotorWorld":
            MessageLookupByLibrary.simpleMessage("عالم السيارات"),
        "profileMustProvideTradeLicenseOrID":
            MessageLookupByLibrary.simpleMessage(
                "يجب تقديم الرخصة التجارية أو صورة الهوية على الأقل"),
        "profileNationality": MessageLookupByLibrary.simpleMessage("الجنسية"),
        "profileOptionalImageMessage": m23,
        "profileOptionalImageTitle": m24,
        "profilePhone": MessageLookupByLibrary.simpleMessage("الهاتف"),
        "profilePleaseAddLocation":
            MessageLookupByLibrary.simpleMessage("يرجى إضافة موقعك"),
        "profilePleaseAddPhoto":
            MessageLookupByLibrary.simpleMessage("يرجى إضافة صورة"),
        "profilePleaseEnterArabicFirstName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال الاسم الأول بالعربية"),
        "profilePleaseEnterEmail": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال البريد الإلكتروني"),
        "profilePleaseEnterEnglishFirstName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال الاسم الأول بالإنجليزية"),
        "profilePleaseEnterEnglishLastName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال اسم العائلة بالإنجليزية"),
        "profilePleaseEnterFirstNameArabic":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال الاسم الأول بالعربية"),
        "profilePleaseEnterLastNameArabic":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال اسم العائلة بالعربية"),
        "profilePleaseEnterPhoneNumber":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال رقم الهاتف"),
        "profilePleaseEnterUsername":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال اسم المستخدم"),
        "profilePleaseEnterValidEmail": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال بريد إلكتروني صحيح"),
        "profilePleaseEnterValidFirstName":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال اسم أول صحيح"),
        "profilePleaseEnterValidGmailAccount":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال حساب Gmail صحيح"),
        "profilePleaseEnterValidLastName":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال اسم عائلة صحيح"),
        "profilePleaseEnterValidShopNumber":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال رقم محل صحيح"),
        "profilePleaseEnterValidUsername":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال اسم مستخدم صحيح"),
        "profilePleaseEnterWhatsAppNumber":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال رقم واتساب"),
        "profilePleaseFillRequiredFields": MessageLookupByLibrary.simpleMessage(
            "يرجى تعبئة جميع الحقول المطلوبة"),
        "profilePleaseSelectAge":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار العمر"),
        "profilePleaseSelectCity":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار المدينة"),
        "profilePleaseSelectCountry":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار الدولة"),
        "profilePleaseSelectGender":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار الجنس"),
        "profilePleaseSelectNationality":
            MessageLookupByLibrary.simpleMessage("يرجى اختيار الجنسية"),
        "profileSelectMotorWorld":
            MessageLookupByLibrary.simpleMessage("اختر عالم السيارات"),
        "profileShopNumber": MessageLookupByLibrary.simpleMessage("رقم المحل"),
        "profileSubscriberType":
            MessageLookupByLibrary.simpleMessage("نوع المشترك"),
        "profileTradeLicenseRequired": MessageLookupByLibrary.simpleMessage(
            "الرخصة التجارية مطلوبة لهذا النوع من الحساب"),
        "profileUpdate": MessageLookupByLibrary.simpleMessage("تحديث"),
        "profileUpdatingProfile":
            MessageLookupByLibrary.simpleMessage("جاري تحديث الملف..."),
        "profileUserName": MessageLookupByLibrary.simpleMessage("اسم المستخدم"),
        "profileUserNameAtDamarota":
            MessageLookupByLibrary.simpleMessage("UserName@damarota.com"),
        "profileVerificationLabel":
            MessageLookupByLibrary.simpleMessage("(التحقق)"),
        "readAll": MessageLookupByLibrary.simpleMessage("قراءة الكل"),
        "receiptPdfShareText":
            MessageLookupByLibrary.simpleMessage("ملف PDF للإيصال"),
        "receiptPreviewNotReady":
            MessageLookupByLibrary.simpleMessage("معاينة الإيصال غير جاهزة"),
        "recordFromCamera":
            MessageLookupByLibrary.simpleMessage("تسجيل من الكاميرا"),
        "refundForLackOfEngagement":
            MessageLookupByLibrary.simpleMessage("-  إعادة المال لعدم التفاعل"),
        "regionalSpecs":
            MessageLookupByLibrary.simpleMessage("المواصفات الإقليمية"),
        "registerArabicLastTradeName": MessageLookupByLibrary.simpleMessage(
            "اسم العائلة التجاري بالعربية"),
        "registerArabicTradeName":
            MessageLookupByLibrary.simpleMessage("الاسم التجاري بالعربية"),
        "registerCoverImage":
            MessageLookupByLibrary.simpleMessage("صورة الغلاف"),
        "registerEnTradeName":
            MessageLookupByLibrary.simpleMessage("الاسم التجاري بالإنجليزية"),
        "registerFailedToAcquireLocation":
            MessageLookupByLibrary.simpleMessage("فشل الحصول على الموقع"),
        "registerLocationAcquiredSuccess":
            MessageLookupByLibrary.simpleMessage("تم الحصول على الموقع بنجاح"),
        "registerPasswordMinLength": MessageLookupByLibrary.simpleMessage(
            "يجب أن تتكون كلمة المرور من 8 أحرف على الأقل"),
        "registerPleaseEnterEnFirstName": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال الاسم الأول بالإنجليزية"),
        "registerPleaseEnterEnLastName": MessageLookupByLibrary.simpleMessage(
            "يرجى إدخال اسم العائلة بالإنجليزية"),
        "registerPleaseEnterValidArFirstName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال الاسم الأول بالعربية"),
        "registerPleaseEnterValidArLastName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال اسم العائلة بالعربية"),
        "registerPleaseEnterValidEnFirstName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال الاسم الأول بالإنجليزية"),
        "registerPleaseEnterValidEnLastName":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال اسم العائلة بالإنجليزية"),
        "registerPleaseEnterValidPassword":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال كلمة مرور صحيحة"),
        "registerPleaseEnterValidTradeName":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال اسم تجاري صحيح"),
        "registerPleaseEnterValidUaeWhatsAppNumber":
            MessageLookupByLibrary.simpleMessage(
                "يرجى إدخال رقم واتساب إماراتي صحيح"),
        "registerProfileImage":
            MessageLookupByLibrary.simpleMessage("صورة الملف الشخصي"),
        "registrationCommercialSubscriber":
            MessageLookupByLibrary.simpleMessage("مشترك تجاري"),
        "registrationMember":
            MessageLookupByLibrary.simpleMessage("تسجيل متابع"),
        "registrationPersonalSubscriber":
            MessageLookupByLibrary.simpleMessage("مشترك شخصي"),
        "registrationRequired":
            MessageLookupByLibrary.simpleMessage("التسجيل مطلوب"),
        "remove": MessageLookupByLibrary.simpleMessage("إزالة"),
        "rent": MessageLookupByLibrary.simpleMessage("رينت"),
        "rentType": MessageLookupByLibrary.simpleMessage("نوع الإيجار"),
        "rentTypeDaily": MessageLookupByLibrary.simpleMessage("يومي"),
        "rentTypeMonthly": MessageLookupByLibrary.simpleMessage("شهري"),
        "rentTypePriceLabel": m25,
        "rentTypePriceNumberHint": m26,
        "rentTypeWeekly": MessageLookupByLibrary.simpleMessage("أسبوعي"),
        "rentTypeYearly": MessageLookupByLibrary.simpleMessage("سنوي"),
        "report": MessageLookupByLibrary.simpleMessage("إبلاغ"),
        "reports": MessageLookupByLibrary.simpleMessage("الإبلاغات"),
        "resetLabel": MessageLookupByLibrary.simpleMessage("إعادة تعيين"),
        "results": MessageLookupByLibrary.simpleMessage("النتائج"),
        "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
        "saleDuc": MessageLookupByLibrary.simpleMessage("بيع DUC"),
        "save": MessageLookupByLibrary.simpleMessage("حفظ"),
        "saved": MessageLookupByLibrary.simpleMessage("تم الحفظ"),
        "scanMe": MessageLookupByLibrary.simpleMessage("امسح ضوئيًا"),
        "scanThisCodeToStartWhatsappChat": MessageLookupByLibrary.simpleMessage(
            "امسح هذا الرمز لبدء محادثة واتساب مع داماروتا"),
        "search": MessageLookupByLibrary.simpleMessage("بحث"),
        "searchCarMake":
            MessageLookupByLibrary.simpleMessage("البحث عن ماركة السيارة"),
        "searchCars": MessageLookupByLibrary.simpleMessage("البحث عن سيارات"),
        "searchForUser":
            MessageLookupByLibrary.simpleMessage("ابحث عن مستخدم..."),
        "searchHint":
            MessageLookupByLibrary.simpleMessage("مثال: تويوتا كامري 2025"),
        "searchKey": MessageLookupByLibrary.simpleMessage("كلمة البحث"),
        "searchKeyOptional":
            MessageLookupByLibrary.simpleMessage("كلمة البحث (اختياري)"),
        "searchKeyRequired":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال كلمة بحث"),
        "seats": MessageLookupByLibrary.simpleMessage("المقاعد"),
        "secondaryDamages":
            MessageLookupByLibrary.simpleMessage("الأضرار الثانوية"),
        "seeAllFlashs": MessageLookupByLibrary.simpleMessage("عرض كل الفلاش"),
        "seeAllTrends": MessageLookupByLibrary.simpleMessage("عرض كل الترندز"),
        "seeAllTurbos": MessageLookupByLibrary.simpleMessage("عرض كل التيربو"),
        "seeDetails": MessageLookupByLibrary.simpleMessage("عرض التفاصيل"),
        "select": MessageLookupByLibrary.simpleMessage("اختر"),
        "selectAll": MessageLookupByLibrary.simpleMessage("تحديد الكل"),
        "selectAtLeastOneOption": MessageLookupByLibrary.simpleMessage(
            "يرجى اختيار خيار واحد على الأقل"),
        "selectCarMake":
            MessageLookupByLibrary.simpleMessage("اختر ماركة السيارة"),
        "selectCarMakeFirst":
            MessageLookupByLibrary.simpleMessage("اختر الماركة أولاً"),
        "selectCarModel": MessageLookupByLibrary.simpleMessage("اختر الموديل"),
        "selectCarModelFirst":
            MessageLookupByLibrary.simpleMessage("اختر الموديل أولاً"),
        "selectCarTrim": MessageLookupByLibrary.simpleMessage("اختر الفئة"),
        "selectFormType":
            MessageLookupByLibrary.simpleMessage("اختر نوع النموذج"),
        "selectImagesAndTitle": MessageLookupByLibrary.simpleMessage(
            "يرجى اختيار صور وإضافة عنوان"),
        "selectMediaAndTitle": MessageLookupByLibrary.simpleMessage(
            "يرجى اختيار صورة أو فيديو وإضافة عنوان"),
        "selectModelYear": MessageLookupByLibrary.simpleMessage("اختر السنة"),
        "selectMotorWorld":
            MessageLookupByLibrary.simpleMessage("اختر عالم السيارات"),
        "selectOptions": MessageLookupByLibrary.simpleMessage("اختر الخيارات"),
        "selectOptionsLabel":
            MessageLookupByLibrary.simpleMessage("اختر الخيارات"),
        "selectPhotosLabel": MessageLookupByLibrary.simpleMessage("اختر الصور"),
        "selectYearRangeHint": MessageLookupByLibrary.simpleMessage(
            "اختر نطاق سنة الصنع باستخدام شريط التمرير أو الحقول أدناه."),
        "selectedCountLabel": m27,
        "selectingCar1": MessageLookupByLibrary.simpleMessage(
            "اختيار سيارة ١ — استخدم الفلاتر أدناه"),
        "selectingCar2": MessageLookupByLibrary.simpleMessage(
            "اختيار سيارة ٢ — استخدم الفلاتر أدناه"),
        "sell": MessageLookupByLibrary.simpleMessage("سيل"),
        "sellingCountry": MessageLookupByLibrary.simpleMessage("دولة البيع"),
        "sellingCountryExportOnly":
            MessageLookupByLibrary.simpleMessage("البيع للتصدير فقط"),
        "sellingCountryLabel":
            MessageLookupByLibrary.simpleMessage("بلد البيع"),
        "sellingCountryUAEAndExport": MessageLookupByLibrary.simpleMessage(
            "البيع داخل الإمارات والتصدير"),
        "sellingCountryUAEOnly":
            MessageLookupByLibrary.simpleMessage("البيع داخل الإمارات فقط"),
        "send": MessageLookupByLibrary.simpleMessage("إرسال"),
        "sendw": MessageLookupByLibrary.simpleMessage("أرسل عبر واتساب"),
        "serverErrorTryAgain": MessageLookupByLibrary.simpleMessage(
            "حدث خطأ ما، برجاء المحاولة مرة أخرى"),
        "servicesWithAdvancedMarketingTools":
            MessageLookupByLibrary.simpleMessage(
                "- خدمات باستخدام أدوات التسويق المتقدمة"),
        "settings": MessageLookupByLibrary.simpleMessage("الإعدادات"),
        "share": MessageLookupByLibrary.simpleMessage("مشاركة"),
        "shareWith": MessageLookupByLibrary.simpleMessage("شارك مع"),
        "shareWithAll": MessageLookupByLibrary.simpleMessage("شارك مع الكل"),
        "shareWithAllFollowers":
            MessageLookupByLibrary.simpleMessage("شارك مع الكل المتابعين"),
        "shareWithAllFollowersAndSubscribers":
            MessageLookupByLibrary.simpleMessage(
                "شارك مع الكل المتابعين والمشتركين"),
        "shareWithAllFollowersAndSubscribersAndVisitors":
            MessageLookupByLibrary.simpleMessage(
                "شارك مع الكل المتابعين والمشتركين والزوار"),
        "shareWithAllSubscribers":
            MessageLookupByLibrary.simpleMessage("شارك مع الكل المشتركين"),
        "shareWithAllVisitors":
            MessageLookupByLibrary.simpleMessage("شارك مع الكل الزوار"),
        "shareWithClients":
            MessageLookupByLibrary.simpleMessage("شارك مع العملاء"),
        "shareWithColleagues":
            MessageLookupByLibrary.simpleMessage("شارك مع الزملاء"),
        "shareWithCustomers":
            MessageLookupByLibrary.simpleMessage("شارك مع العملاء"),
        "shareWithFamily":
            MessageLookupByLibrary.simpleMessage("شارك مع العائلة"),
        "shareWithFollowers":
            MessageLookupByLibrary.simpleMessage("شارك مع المتابعين"),
        "shareWithFriends":
            MessageLookupByLibrary.simpleMessage("شارك مع الأصدقاء"),
        "shareWithPartners":
            MessageLookupByLibrary.simpleMessage("شارك مع الشركاء"),
        "shareWithSubscribers":
            MessageLookupByLibrary.simpleMessage("شارك مع المشتركين"),
        "shareWithVisitors":
            MessageLookupByLibrary.simpleMessage("شارك مع الزوار"),
        "showResults": MessageLookupByLibrary.simpleMessage("عرض النتائج"),
        "showResultsWithCount": m28,
        "smartLaunchFree":
            MessageLookupByLibrary.simpleMessage("إطلاق ذكي - مجاني"),
        "socialLinks": MessageLookupByLibrary.simpleMessage("روابط التواصل"),
        "sold": MessageLookupByLibrary.simpleMessage("مباع"),
        "soldAdds": MessageLookupByLibrary.simpleMessage("المباع"),
        "soldTab": MessageLookupByLibrary.simpleMessage("مباع"),
        "soon": MessageLookupByLibrary.simpleMessage("قريباً"),
        "sortAlphabetically":
            MessageLookupByLibrary.simpleMessage("ترتيب أبجدي"),
        "sortByFollowingStatus":
            MessageLookupByLibrary.simpleMessage("ترتيب حسب حالة المتابعة"),
        "sortLabel": MessageLookupByLibrary.simpleMessage("ترتيب"),
        "sortList": MessageLookupByLibrary.simpleMessage("ترتيب القائمة"),
        "sortNewest": MessageLookupByLibrary.simpleMessage("الأحدث إلى الأقدم"),
        "sortOldest": MessageLookupByLibrary.simpleMessage("الأقدم إلى الأحدث"),
        "sortOptions": MessageLookupByLibrary.simpleMessage("خيارات الترتيب"),
        "speakYourFilterOrKeywords":
            MessageLookupByLibrary.simpleMessage("قل فلترك أو كلمات البحث."),
        "specMake": MessageLookupByLibrary.simpleMessage("الماركة"),
        "specModel": MessageLookupByLibrary.simpleMessage("الموديل"),
        "specPrice": MessageLookupByLibrary.simpleMessage("السعر"),
        "specTrim": MessageLookupByLibrary.simpleMessage("الفئة"),
        "specYear": MessageLookupByLibrary.simpleMessage("السنة"),
        "specificationInformation":
            MessageLookupByLibrary.simpleMessage("معلومات المواصفات"),
        "specifications": MessageLookupByLibrary.simpleMessage("المواصفات"),
        "specsTrim": MessageLookupByLibrary.simpleMessage("الطراز"),
        "speechInitFailed": MessageLookupByLibrary.simpleMessage(
            "فشل تهيئة خدمة التعرف على الصوت"),
        "speechNotAvailable": MessageLookupByLibrary.simpleMessage(
            "التعرف على الصوت غير متاح على هذا الجهاز"),
        "speechTimeoutTryAgain": MessageLookupByLibrary.simpleMessage(
            "انتهت مهلة الاستماع. حاول مرة أخرى."),
        "start": MessageLookupByLibrary.simpleMessage("البدء"),
        "startConversation":
            MessageLookupByLibrary.simpleMessage("ابدأ المحادثة الآن"),
        "startConversationNow":
            MessageLookupByLibrary.simpleMessage("ابدأ المحادثة الآن"),
        "startForFree": MessageLookupByLibrary.simpleMessage("- ابدأ مجانا!"),
        "startYourJourneyWithARangeOfPackagesSuitableForIndividualsAndBusinesses":
            MessageLookupByLibrary.simpleMessage(
                "ابدأ رحلتك بمجموعة من الباقات المناسبة للأفراد والشركات (الملاك, الوسطاء, التجار, الشركات, المزادات, والمعارض) داخل خطة تلبي اهدافك للعرض, التسويق, والاتصال بأدوات فعالة وسهلة للوصول إلى عملائك المستهدفين."),
        "statistics": MessageLookupByLibrary.simpleMessage("الإحصائيات"),
        "statisticsTab": MessageLookupByLibrary.simpleMessage("إحصائيات"),
        "statsAdds": MessageLookupByLibrary.simpleMessage("الإعلانات"),
        "statsFlashs": MessageLookupByLibrary.simpleMessage("الفلاش"),
        "statsGeneralStatistics":
            MessageLookupByLibrary.simpleMessage("الإحصائيات العامة"),
        "statsPostsSection": MessageLookupByLibrary.simpleMessage("المنشورات"),
        "statsRating": MessageLookupByLibrary.simpleMessage("التقييم"),
        "statsSolds": MessageLookupByLibrary.simpleMessage("المباع"),
        "statsStock": MessageLookupByLibrary.simpleMessage("المخزون"),
        "statsSubscribers": MessageLookupByLibrary.simpleMessage("المشتركون"),
        "statsTrends": MessageLookupByLibrary.simpleMessage("الترندات"),
        "statsTrendsAndFlashs":
            MessageLookupByLibrary.simpleMessage("الترندات والفلاش"),
        "statsTurbos": MessageLookupByLibrary.simpleMessage("التيربو"),
        "statsTurbosSection": MessageLookupByLibrary.simpleMessage("التيربو"),
        "statsVisitors": MessageLookupByLibrary.simpleMessage("الزوار"),
        "steeringSide": MessageLookupByLibrary.simpleMessage("جهة المقود"),
        "subCategoryNotFound": MessageLookupByLibrary.simpleMessage(
            "فشل في العثور على الفئة الفرعية"),
        "subscriberProfile":
            MessageLookupByLibrary.simpleMessage("ملف المشترك"),
        "subscribersWithCount": m29,
        "subscriptionPlan":
            MessageLookupByLibrary.simpleMessage("خطة الاشتراك"),
        "sunRoof": MessageLookupByLibrary.simpleMessage("سقف شمسي"),
        "takeFromCamera":
            MessageLookupByLibrary.simpleMessage("التقط من الكاميرا"),
        "tapMicrophoneToStart": MessageLookupByLibrary.simpleMessage(
            "اضغط على الميكروفون لبدء التحدث..."),
        "technicalInformation":
            MessageLookupByLibrary.simpleMessage("المعلومات الفنية"),
        "thankYouForTrustingUs":
            MessageLookupByLibrary.simpleMessage("شكرا لك على الثقة!"),
        "thisCategoryWillBeAvailableSoon": MessageLookupByLibrary.simpleMessage(
            "هذه الفئة ستكون متاحة قريبًا."),
        "thisPrivacyPolicyExplainsHowWeCollectUseDiscloseAndSafeguardYourInformationWhenYouAccessOrUseOurApplication":
            MessageLookupByLibrary.simpleMessage(
                "هذه السياسة الخصوصية تشرح كيف نجمع ونستخدم ونعرض ونحمي معلوماتك عندما تصل أو تستخدم خدماتنا."),
        "threads": MessageLookupByLibrary.simpleMessage("ثريدز"),
        "tierBronze": MessageLookupByLibrary.simpleMessage("برونزية"),
        "tierFree": MessageLookupByLibrary.simpleMessage("مجانية"),
        "tierGold": MessageLookupByLibrary.simpleMessage("ذهبية"),
        "tierSilver": MessageLookupByLibrary.simpleMessage("فضية"),
        "tiktok": MessageLookupByLibrary.simpleMessage("تيكتوك"),
        "titleValidationError":
            MessageLookupByLibrary.simpleMessage("يرجى إدخال عنوان صحيح"),
        "toLabel": MessageLookupByLibrary.simpleMessage("إلى"),
        "toYearMustBeBetween": m30,
        "totally": MessageLookupByLibrary.simpleMessage("الإجمالي"),
        "transmission": MessageLookupByLibrary.simpleMessage("ناقل الحركة"),
        "trends": MessageLookupByLibrary.simpleMessage("ترندز"),
        "trendsList": MessageLookupByLibrary.simpleMessage("قائمة الترندز"),
        "trustedSeller": MessageLookupByLibrary.simpleMessage("بائع موثوق"),
        "tryAgain": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
        "tryAgainLater":
            MessageLookupByLibrary.simpleMessage("حاول مرة أخرى لاحقاً"),
        "turbos": MessageLookupByLibrary.simpleMessage("تيربو"),
        "turbosList": MessageLookupByLibrary.simpleMessage("قائمة التيربو"),
        "tweetAds": MessageLookupByLibrary.simpleMessage("إعلانات التغريدة"),
        "typeMessage": MessageLookupByLibrary.simpleMessage("اكتب رسالة..."),
        "uae": MessageLookupByLibrary.simpleMessage("الإمارة العربية المتحدة"),
        "uaePrice": MessageLookupByLibrary.simpleMessage("السعر بالإمارات"),
        "uaePriceNumber":
            MessageLookupByLibrary.simpleMessage("رقم السعر بالإمارات"),
        "uaePriceNumberHint":
            MessageLookupByLibrary.simpleMessage("رقم سعر الإمارات"),
        "unFriend": MessageLookupByLibrary.simpleMessage("إلغاء صديق"),
        "unRead": MessageLookupByLibrary.simpleMessage("غير مقروء"),
        "unableToDetectYearsInRange": MessageLookupByLibrary.simpleMessage(
            "تعذر تحديد سنوات ضمن هذا النطاق."),
        "unableToMakeCall":
            MessageLookupByLibrary.simpleMessage("غير قادر على إجراء المكالمة"),
        "unfollow": MessageLookupByLibrary.simpleMessage("إلغاء المتابعة"),
        "unknownCarMake": MessageLookupByLibrary.simpleMessage("غير معروف"),
        "unknownSender": MessageLookupByLibrary.simpleMessage("مرسل غير معروف"),
        "updatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("تم التحديث بنجاح"),
        "usd": MessageLookupByLibrary.simpleMessage("دولار"),
        "useStandardForm": MessageLookupByLibrary.simpleMessage(
            "استخدم نموذجنا القياسي لإنشاء إعلانك"),
        "userIdNotAvailable":
            MessageLookupByLibrary.simpleMessage("معرف المستخدم غير متاح"),
        "vehicleTitle3Wheels": MessageLookupByLibrary.simpleMessage("3 عجلات"),
        "vehicleTitleAmbulance": MessageLookupByLibrary.simpleMessage("إسعاف"),
        "vehicleTitleAtv": MessageLookupByLibrary.simpleMessage("دراجة رباعية"),
        "vehicleTitleBus": MessageLookupByLibrary.simpleMessage("أتوبيس"),
        "vehicleTitleCaravan": MessageLookupByLibrary.simpleMessage("كارافان"),
        "vehicleTitleClassicCars":
            MessageLookupByLibrary.simpleMessage("سيارات كلاسيك"),
        "vehicleTitleConvertible":
            MessageLookupByLibrary.simpleMessage("قابلة للتحويل"),
        "vehicleTitleCoupe": MessageLookupByLibrary.simpleMessage("كوبيه"),
        "vehicleTitleCuv": MessageLookupByLibrary.simpleMessage("سي يو في"),
        "vehicleTitleEquipment": MessageLookupByLibrary.simpleMessage("معدات"),
        "vehicleTitleGolfCart":
            MessageLookupByLibrary.simpleMessage("عربة جولف"),
        "vehicleTitleGrandTourer":
            MessageLookupByLibrary.simpleMessage("جراند تورر"),
        "vehicleTitleHatch": MessageLookupByLibrary.simpleMessage("هاتشباك"),
        "vehicleTitleJetWater": MessageLookupByLibrary.simpleMessage("جت سكي"),
        "vehicleTitleLimousine":
            MessageLookupByLibrary.simpleMessage("ليموزين"),
        "vehicleTitleMicro": MessageLookupByLibrary.simpleMessage("مايكرو"),
        "vehicleTitleMinibus": MessageLookupByLibrary.simpleMessage("ميني باص"),
        "vehicleTitleMinivan": MessageLookupByLibrary.simpleMessage("ميني فان"),
        "vehicleTitleModifiedCars":
            MessageLookupByLibrary.simpleMessage("سيارات معدلة"),
        "vehicleTitleMpv":
            MessageLookupByLibrary.simpleMessage("سيارات عائلية (MPV)"),
        "vehicleTitlePick": MessageLookupByLibrary.simpleMessage("بيك أب"),
        "vehicleTitleSedan": MessageLookupByLibrary.simpleMessage("سيدان"),
        "vehicleTitleSightSeeing":
            MessageLookupByLibrary.simpleMessage("جولات سياحية"),
        "vehicleTitleSpecialPurpose":
            MessageLookupByLibrary.simpleMessage("أغراض خاصة"),
        "vehicleTitleStation": MessageLookupByLibrary.simpleMessage("ستيشن"),
        "vehicleTitleSuperSport":
            MessageLookupByLibrary.simpleMessage("سوبر سبورت"),
        "vehicleTitleSuv":
            MessageLookupByLibrary.simpleMessage("دفع رباعي (SUV)"),
        "vehicleTitleTrailer": MessageLookupByLibrary.simpleMessage("مقطورة"),
        "vehicleTitleTruck": MessageLookupByLibrary.simpleMessage("شاحنة"),
        "vehicleTitleUtv": MessageLookupByLibrary.simpleMessage("يو تي في"),
        "vehicleTitleVan": MessageLookupByLibrary.simpleMessage("فان"),
        "videoDurationHint": MessageLookupByLibrary.simpleMessage(
            "المدة المفضلة للفيديو 30 ثانية، ولكن يمكنك رفع فيديو أطول من ذلك لو احتجت."),
        "videoTooLargeError": MessageLookupByLibrary.simpleMessage(
            "الفيديو كبير جدًا. يرجى اختيار فيديو أصغر من 50 ميجابايت"),
        "view": MessageLookupByLibrary.simpleMessage("عرض"),
        "views": MessageLookupByLibrary.simpleMessage("المشاهدات"),
        "visitOurSocialMediaSites": MessageLookupByLibrary.simpleMessage(
            "زيارة مواقع التواصل الاجتماعي:"),
        "voiceFeaturePending": MessageLookupByLibrary.simpleMessage(
            "الرسائل الصوتية تحتاج تفعيل من الباك اند"),
        "voiceLabel": MessageLookupByLibrary.simpleMessage("صوتي"),
        "voiceMessage": MessageLookupByLibrary.simpleMessage("رسالة صوتية"),
        "voiceSearch": MessageLookupByLibrary.simpleMessage("البحث الصوتي"),
        "warranty": MessageLookupByLibrary.simpleMessage("الضمان"),
        "warrantyCertified": MessageLookupByLibrary.simpleMessage("ضمان معتمد"),
        "warrantyLabel": MessageLookupByLibrary.simpleMessage("الضمان"),
        "warrantySellerUntilDelivery":
            MessageLookupByLibrary.simpleMessage("ضمان البائع حتى التسليم"),
        "warrantySellerUntilRegistration":
            MessageLookupByLibrary.simpleMessage("ضمان البائع حتى التسجيل"),
        "warrantyUAEAgent":
            MessageLookupByLibrary.simpleMessage("ضمان وكيل الإمارات"),
        "weAimToBuildADigitalCommunityAmongVisitorsFollowersAndSubscribers":
            MessageLookupByLibrary.simpleMessage(
                "نهدف لبناء مجتمع رقمي فريد بين الزوار والمتابعين والمشتركين."),
        "weDoNotSellOrShareYourPersonalInformationWithThirdPartiesWithoutYourConsent":
            MessageLookupByLibrary.simpleMessage(
                "نحن لا نبيع أو نشارك معلوماتك الشخصية مع الأطراف الثالثة دون إذنك، إلا إذا كان ذلك مطلوبًا بموجب القانون."),
        "weOnlyCollectDataThatIsNecessaryForTheOperationOfOurServices":
            MessageLookupByLibrary.simpleMessage(
                "نحن نجمع فقط البيانات التي هي ضرورية لعملية الخدمات، مثل المعلومات الأساسية للحساب، الإحصائيات الاستخدام، والتفضيلات."),
        "weStriveToBeTheLeaderInCredibleDigitalMarketingAndAdvertising":
            MessageLookupByLibrary.simpleMessage(
                "نحن نحاول أن نكون الرائد في التسويق الرقمي والإعلان الموثوق, مما يؤدي إلى نمو المبيعات المستدام لعملائنا من خلال محتوى الإعلان المبتكر والمميز الذي ينظم الجمهور المستهدف ويبني مجتمعنا الحقيقي (داماروتا)."),
        "weeklyPriceLabel":
            MessageLookupByLibrary.simpleMessage("السعر الاسبوعي"),
        "welcomeBack": MessageLookupByLibrary.simpleMessage("مرحباً بعودتك"),
        "wereExcitedToHaveYouBack":
            MessageLookupByLibrary.simpleMessage("سعداء برجوعك."),
        "whatsApp": MessageLookupByLibrary.simpleMessage("واتساب"),
        "whatsAppBusinessAccount":
            MessageLookupByLibrary.simpleMessage("حساب واتساب للأعمال"),
        "whatsAppNumber": MessageLookupByLibrary.simpleMessage("رقم واتساب"),
        "whatsapp": MessageLookupByLibrary.simpleMessage("واتساب"),
        "world": MessageLookupByLibrary.simpleMessage("العالم"),
        "writeSomethingAboutYourself":
            MessageLookupByLibrary.simpleMessage("اكتب شيئاً عن نفسك..."),
        "yearlyPriceLabel":
            MessageLookupByLibrary.simpleMessage("السعر السنوي"),
        "yes": MessageLookupByLibrary.simpleMessage("نعم"),
        "youAreNowFollowing": m31,
        "youAreNowFollowingUser": m32,
        "youCanAlsoVisitOurWebsite":
            MessageLookupByLibrary.simpleMessage("يمكنك أيضًا زيارة موقعنا"),
        "youHaveUnfollowed": m33,
        "youHaveUnfollowedUser": m34,
        "youMustHaveAtLeast2Images": MessageLookupByLibrary.simpleMessage(
            "يجب أن يكون لديك صورتان على الأقل (بما في ذلك الصورة الرئيسية)"),
        "youMustHaveAtLeast3Images": MessageLookupByLibrary.simpleMessage(
            "يجب أن يكون لديك 3 صور على الأقل"),
        "yourAdds": MessageLookupByLibrary.simpleMessage("إعلاناتك"),
        "yourCommunity": MessageLookupByLibrary.simpleMessage("مجتمعك"),
        "yourOneStopSocialPlatformForTheRealMotorWorld":
            MessageLookupByLibrary.simpleMessage(
                "منصة التواصل الاجتماعي الوحيدة لعالم السيارات الحقيقي, من التجارة الى الاستثمار!"),
        "yourPosts": MessageLookupByLibrary.simpleMessage("منشوراتك"),
        "yourPrivacyIsImportantToUs": MessageLookupByLibrary.simpleMessage(
            "تهمتنا خصوصيتك. نحن ملتزمون بحماية المعلومات الشخصية وضمان تجربة آمنة عند استخدام خدماتنا."),
        "yourReelsStoryBeep":
            MessageLookupByLibrary.simpleMessage("ترندزك، القصص، البيب"),
        "zero": MessageLookupByLibrary.simpleMessage("صفر"),
        "zeroCommissionDirectSale":
            MessageLookupByLibrary.simpleMessage("- 0% قسط, بيع مباشر"),
        "zeroTyping": MessageLookupByLibrary.simpleMessage("صفر / كتابة"),
        "zoneCommercial":
            MessageLookupByLibrary.simpleMessage("منطقة المركبات التجارية"),
        "zoneHeavy":
            MessageLookupByLibrary.simpleMessage("منطقة المركبات الثقيلة"),
        "zoneHighPerformance":
            MessageLookupByLibrary.simpleMessage("منطقة سيارات الأداء العالي"),
        "zoneLightMediumMotors":
            MessageLookupByLibrary.simpleMessage("المركبات الخفيفة والمتوسطة"),
        "zoneLightMediumVehicles": MessageLookupByLibrary.simpleMessage(
            "منطقة المركبات الخفيفة والمتوسطة"),
        "zoneModified":
            MessageLookupByLibrary.simpleMessage("منطقة المركبات المعدلة"),
        "zoneOld":
            MessageLookupByLibrary.simpleMessage("منطقة السيارات القديمة"),
        "zonePowersports": MessageLookupByLibrary.simpleMessage(
            "منطقة مركبات القدرة الرياضية"),
        "zoneRecreation":
            MessageLookupByLibrary.simpleMessage("منطقة مركبات الترفيه"),
        "zoneSpecial":
            MessageLookupByLibrary.simpleMessage("منطقة المركبات الخاصة")
      };
}
