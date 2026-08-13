// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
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
  String get localeName => 'en';

  static String m0(error) => "Registration failed: ${error}";

  static String m1(name) => "Check out ${name} Profile!";

  static String m2(message) => "Connection error: ${message}";

  static String m3(year) => "© ${year} Damarota. All rights reserved.";

  static String m4(percent) => "Coverage ${percent}%";

  static String m5(count) =>
      "${Intl.plural(count, one: '1 Day Ago', other: '${count} Days Ago')}";

  static String m6(count) =>
      "${Intl.plural(count, one: '1 Hour Ago', other: '${count} Hours Ago')}";

  static String m7(count) =>
      "${Intl.plural(count, one: '1 Minute Ago', other: '${count} Minutes Ago')}";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 Second Ago', other: '${count} Seconds Ago')}";

  static String m9(detail) => "Failed to fetch posts: ${detail}";

  static String m10(detail) => "An unexpected error occurred: ${detail}";

  static String m11(message) => "Error: ${message}";

  static String m12(type, condition) => "Filtered: ${type} - ${condition}";

  static String m13(count) => "Followers ${count}";

  static String m14(min, max) => "From year must be between ${min} and ${max}.";

  static String m15(breadcrumb) => "(from your profile: ${breadcrumb})";

  static String m16(fields) => "Missing: ${fields}";

  static String m17(amount) => "${amount} Monthly";

  static String m18(value) => "Must be ≥ ${value}";

  static String m19(value) => "Must be ≤ ${value}";

  static String m20(label) => "You must enter a ${label}";

  static String m21(seconds) => "Resend in ${seconds} s";

  static String m22(imageType) =>
      "You can\'t remove ${imageType} without uploading a replacement";

  static String m23(imageName) =>
      "You can verify your account by uploading this ${imageName}.\nWould you like to continue without it?";

  static String m24(imageName) => "${imageName} is optional";

  static String m25(rentType) => "${rentType} Price";

  static String m26(rentType) => "${rentType} Price Number";

  static String m27(count) => "${count} Selected";

  static String m28(count) => "Show Results (${count})";

  static String m29(count) => "Subscribers ${count}";

  static String m30(min, max) => "To year must be between ${min} and ${max}.";

  static String m31(username) => "You are now following @${username}";

  static String m32(username) => "You are now following @${username}";

  static String m33(username) => "You have unfollowed @${username}";

  static String m34(username) => "You have unfollowed @${username}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "about": MessageLookupByLibrary.simpleMessage("About"),
        "aboutCannotBeEmpty":
            MessageLookupByLibrary.simpleMessage("About cannot be empty"),
        "aboutMe": MessageLookupByLibrary.simpleMessage("About Me"),
        "aboutTab": MessageLookupByLibrary.simpleMessage("About"),
        "account": MessageLookupByLibrary.simpleMessage("Account"),
        "ad": MessageLookupByLibrary.simpleMessage("Ads"),
        "adMainImageHint": MessageLookupByLibrary.simpleMessage(
            "This is the first image buyers see. Our AI will automatically adjust it to match the platform\'s theme."),
        "adMainImageTitle":
            MessageLookupByLibrary.simpleMessage("Main Image (Shown First)"),
        "add": MessageLookupByLibrary.simpleMessage("Add"),
        "addAtLeastOneLink": MessageLookupByLibrary.simpleMessage(
            "Please add at least one social link"),
        "addCoverImage":
            MessageLookupByLibrary.simpleMessage("add Cover Image"),
        "addErrorOccurred": MessageLookupByLibrary.simpleMessage(
            "An error occurred while adding"),
        "addFlash": MessageLookupByLibrary.simpleMessage("Add Flash"),
        "addFriend": MessageLookupByLibrary.simpleMessage("Add Friend"),
        "addImage": MessageLookupByLibrary.simpleMessage("Add Image"),
        "addImages": MessageLookupByLibrary.simpleMessage("Add Images"),
        "addJobsPost": MessageLookupByLibrary.simpleMessage("Add Jobs Post"),
        "addLink": MessageLookupByLibrary.simpleMessage("Add Link"),
        "addMorePhotosLabel": MessageLookupByLibrary.simpleMessage("Add More"),
        "addNewFlash": MessageLookupByLibrary.simpleMessage("New Flash"),
        "addNewJobsPost":
            MessageLookupByLibrary.simpleMessage("Add new jobs post"),
        "addNewPlatePost":
            MessageLookupByLibrary.simpleMessage("Add new plate post"),
        "addNewPost": MessageLookupByLibrary.simpleMessage("New Post"),
        "addNewTrend": MessageLookupByLibrary.simpleMessage("New Trend"),
        "addPlatePost": MessageLookupByLibrary.simpleMessage("Add Plate Post"),
        "addPost": MessageLookupByLibrary.simpleMessage("Add Post"),
        "addPrice": MessageLookupByLibrary.simpleMessage("Add price"),
        "addReelDescription": MessageLookupByLibrary.simpleMessage(
            "Upload a video and add title to publish it."),
        "addReelTitle":
            MessageLookupByLibrary.simpleMessage("Add Video to your Trends"),
        "addStoryDescription": MessageLookupByLibrary.simpleMessage(
            "Upload a story and add title to publish it."),
        "addStoryTitle": MessageLookupByLibrary.simpleMessage("Add your Flash"),
        "addToTurbo": MessageLookupByLibrary.simpleMessage("Add to Turbo"),
        "addTrend": MessageLookupByLibrary.simpleMessage("Add Trend"),
        "addTurbo": MessageLookupByLibrary.simpleMessage("Add Turbo"),
        "addedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Added successfully"),
        "addedToTurboSuccess": MessageLookupByLibrary.simpleMessage(
            "The post has been successfully added to Turbo for 24 hours!"),
        "additionalImagesTitle":
            MessageLookupByLibrary.simpleMessage("Additional Images"),
        "ads": MessageLookupByLibrary.simpleMessage("Ads"),
        "aed": MessageLookupByLibrary.simpleMessage("AED"),
        "aiForm": MessageLookupByLibrary.simpleMessage("AI Form"),
        "alertCreated":
            MessageLookupByLibrary.simpleMessage("Offer Price Created!"),
        "alertCreatedDesc": MessageLookupByLibrary.simpleMessage(
            "We\'ll notify you when a matching car is listed."),
        "alertCreatedSuccessfully": MessageLookupByLibrary.simpleMessage(
            "Offer Price created successfully"),
        "allRightsReserved":
            MessageLookupByLibrary.simpleMessage("All rights reserved"),
        "allRoadsLeadTo":
            MessageLookupByLibrary.simpleMessage("All roads lead to"),
        "amountHint": MessageLookupByLibrary.simpleMessage("Amount"),
        "android": MessageLookupByLibrary.simpleMessage("Android"),
        "approved": MessageLookupByLibrary.simpleMessage("Approved"),
        "areYouSureYouWantToDeleteYourAccount":
            MessageLookupByLibrary.simpleMessage(
                "Are you sure you want to delete your account?"),
        "areYouSureYouWantToLogout": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to logout?"),
        "askDamarota": MessageLookupByLibrary.simpleMessage("Ask Damarota"),
        "askUs": MessageLookupByLibrary.simpleMessage("Ask Us"),
        "askUsLowercase": MessageLookupByLibrary.simpleMessage("Ask us"),
        "asking": MessageLookupByLibrary.simpleMessage("Asking"),
        "askingPrice": MessageLookupByLibrary.simpleMessage("Asking Price"),
        "auction": MessageLookupByLibrary.simpleMessage("Auction"),
        "authConfirm": MessageLookupByLibrary.simpleMessage("Confirm"),
        "authPhoneOrWhatsAppMissing": MessageLookupByLibrary.simpleMessage(
            "Phone or WhatsApp number is missing"),
        "authPleaseAddProfileAndCoverPhotos":
            MessageLookupByLibrary.simpleMessage(
                "Please add profile and cover photos"),
        "authPleaseFixErrorsInForm": MessageLookupByLibrary.simpleMessage(
            "Please fix the errors in the form"),
        "authRegistrationFailed": m0,
        "available": MessageLookupByLibrary.simpleMessage("Available"),
        "avoidReligiousPolitical": MessageLookupByLibrary.simpleMessage(
            "Avoid using religious or political phrases or images."),
        "becomeAMember":
            MessageLookupByLibrary.simpleMessage("Become a Member"),
        "becomeMemberCommercial":
            MessageLookupByLibrary.simpleMessage("Commercial"),
        "becomeMemberCommercialDesc": MessageLookupByLibrary.simpleMessage(
            "Subscribe and show your product on app"),
        "becomeMemberFollower":
            MessageLookupByLibrary.simpleMessage("Follower"),
        "becomeMemberFollowerDesc": MessageLookupByLibrary.simpleMessage(
            "Follow, shop and interact with products"),
        "becomeMemberPersonal":
            MessageLookupByLibrary.simpleMessage("Personal"),
        "becomeMemberPersonalDesc": MessageLookupByLibrary.simpleMessage(
            "Subscribe, have a vehicle you want to buy"),
        "becomeMemberSubscriber":
            MessageLookupByLibrary.simpleMessage("Subscriber"),
        "becomeMemberSubscriberDesc": MessageLookupByLibrary.simpleMessage(
            "Subscribe and view your products with us here"),
        "beep": MessageLookupByLibrary.simpleMessage("Beep"),
        "bestForCommercialAndMarketingBrokers":
            MessageLookupByLibrary.simpleMessage(
                "- Best for commercial and marketing brokers"),
        "bodyLabel": MessageLookupByLibrary.simpleMessage("Body"),
        "bodyType": MessageLookupByLibrary.simpleMessage("Body Type"),
        "bodyTypeBus": MessageLookupByLibrary.simpleMessage("Bus"),
        "bodyTypeCaravan": MessageLookupByLibrary.simpleMessage("Caravan"),
        "bodyTypeClassicCars":
            MessageLookupByLibrary.simpleMessage("Classic Cars"),
        "bodyTypeMpv": MessageLookupByLibrary.simpleMessage("Mpv"),
        "bodyTypeSuperSport":
            MessageLookupByLibrary.simpleMessage("Super Sport"),
        "bodyTypeTruck": MessageLookupByLibrary.simpleMessage("Truck"),
        "boostYourAutomotiveBusiness": MessageLookupByLibrary.simpleMessage(
            "Boost your automotive business!\n\nAll roads lead to \'داماروتا | Damarota\'"),
        "brandInformation":
            MessageLookupByLibrary.simpleMessage("Brand Information"),
        "browseAsGuest":
            MessageLookupByLibrary.simpleMessage("Browse as Guest"),
        "browseAsGuestOnly":
            MessageLookupByLibrary.simpleMessage("Browse as a guest only"),
        "browsingAsGuest":
            MessageLookupByLibrary.simpleMessage("You\'re browsing as a guest"),
        "budgetLabel": MessageLookupByLibrary.simpleMessage("Budget"),
        "budgetPrice": MessageLookupByLibrary.simpleMessage("Budget Price"),
        "businessActivity":
            MessageLookupByLibrary.simpleMessage("Business Activity"),
        "businessCity": MessageLookupByLibrary.simpleMessage("Business City"),
        "businessCountries":
            MessageLookupByLibrary.simpleMessage("Business Countries"),
        "businessEmirate":
            MessageLookupByLibrary.simpleMessage("Business Emirate"),
        "businessGate": MessageLookupByLibrary.simpleMessage("Business Gate"),
        "businessMotorWorld":
            MessageLookupByLibrary.simpleMessage("Business Motor world"),
        "businessSubscriber":
            MessageLookupByLibrary.simpleMessage("Business Subscriber"),
        "businessZone": MessageLookupByLibrary.simpleMessage("Business Zone"),
        "businessZoneMotor": MessageLookupByLibrary.simpleMessage("Motor"),
        "call": MessageLookupByLibrary.simpleMessage("Call"),
        "calld": MessageLookupByLibrary.simpleMessage("Call Directly"),
        "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
        "cancelAction": MessageLookupByLibrary.simpleMessage("Cancel"),
        "cancelButton": MessageLookupByLibrary.simpleMessage("Cancel"),
        "cantLaunchWhatsapp":
            MessageLookupByLibrary.simpleMessage("Can\'t launch WhatsApp"),
        "car1": MessageLookupByLibrary.simpleMessage("Car 1"),
        "car2": MessageLookupByLibrary.simpleMessage("Car 2"),
        "carCondition": MessageLookupByLibrary.simpleMessage("Car Condition"),
        "carMake": MessageLookupByLibrary.simpleMessage("Car Make"),
        "carMakeOrigin":
            MessageLookupByLibrary.simpleMessage("Car Make Origin"),
        "carModel": MessageLookupByLibrary.simpleMessage("Car Model"),
        "carTrim": MessageLookupByLibrary.simpleMessage("Car Trim"),
        "cashOnly": MessageLookupByLibrary.simpleMessage("Cash Only"),
        "categoryComingSoonToast": MessageLookupByLibrary.simpleMessage(
            "This category will be available soon"),
        "changePassword":
            MessageLookupByLibrary.simpleMessage("Change Password"),
        "changePasswordButton":
            MessageLookupByLibrary.simpleMessage("Update Password"),
        "changePasswordConfirmHint":
            MessageLookupByLibrary.simpleMessage("Confirm New Password"),
        "changePasswordCurrentEmpty":
            MessageLookupByLibrary.simpleMessage("Enter your current password"),
        "changePasswordCurrentHint":
            MessageLookupByLibrary.simpleMessage("Current Password"),
        "changePasswordFailed": MessageLookupByLibrary.simpleMessage(
            "Could not update password. Try again later."),
        "changePasswordMismatch": MessageLookupByLibrary.simpleMessage(
            "New password and confirmation do not match."),
        "changePasswordNewEmpty":
            MessageLookupByLibrary.simpleMessage("Enter a new password"),
        "changePasswordNewHint":
            MessageLookupByLibrary.simpleMessage("New Password"),
        "changePasswordNoMatch":
            MessageLookupByLibrary.simpleMessage("Passwords do not match"),
        "changePasswordStrong":
            MessageLookupByLibrary.simpleMessage("Strong password ✅"),
        "changePasswordTitle":
            MessageLookupByLibrary.simpleMessage("Change Password"),
        "changePasswordUserNotFound": MessageLookupByLibrary.simpleMessage(
            "Account not found. Please log in again."),
        "changePasswordWeak":
            MessageLookupByLibrary.simpleMessage("Weak password"),
        "changePasswordWeakIndicator":
            MessageLookupByLibrary.simpleMessage("Weak password ❌"),
        "changePasswordWrongOldPassword": MessageLookupByLibrary.simpleMessage(
            "Your current password is incorrect. Please try again."),
        "changeSubscription": MessageLookupByLibrary.simpleMessage(
            "To change your subscription plan, please contact technical support"),
        "chat": MessageLookupByLibrary.simpleMessage("Chat"),
        "chatLabel": MessageLookupByLibrary.simpleMessage("Chat"),
        "chatTitle": MessageLookupByLibrary.simpleMessage("Chats"),
        "chats": MessageLookupByLibrary.simpleMessage("Chats"),
        "checkMyProfile": MessageLookupByLibrary.simpleMessage(
            "Check out my profile on Damarota:"),
        "checkOutThisStory": MessageLookupByLibrary.simpleMessage(
            "Check out this Story on Damarota!"),
        "checkOutThisTrend": MessageLookupByLibrary.simpleMessage(
            "Check out this Trend on Damarota!"),
        "checkOutUserProfile": m1,
        "checkThisOffer": MessageLookupByLibrary.simpleMessage(
            "Check out this amazing offer on Damarota:"),
        "checkThisPost":
            MessageLookupByLibrary.simpleMessage("Check this post on Damarota"),
        "checkThisReel": MessageLookupByLibrary.simpleMessage(
            "Check out this reel on Damarota:"),
        "checkThisStory": MessageLookupByLibrary.simpleMessage(
            "Check out this story on Damarota:"),
        "checkYourConnection":
            MessageLookupByLibrary.simpleMessage("Check your connection"),
        "chooseFromGallery":
            MessageLookupByLibrary.simpleMessage("Choose from Gallery"),
        "cityDeals": MessageLookupByLibrary.simpleMessage("Deals City"),
        "cityExport": MessageLookupByLibrary.simpleMessage("Export City"),
        "cityImport": MessageLookupByLibrary.simpleMessage("Import City"),
        "cityIndustry": MessageLookupByLibrary.simpleMessage("Industry City"),
        "cityInvestment":
            MessageLookupByLibrary.simpleMessage("Investment City"),
        "cityJobs": MessageLookupByLibrary.simpleMessage("Jobs City"),
        "cityMarketing": MessageLookupByLibrary.simpleMessage("Marketing City"),
        "cityMotorLabel": MessageLookupByLibrary.simpleMessage("City motor"),
        "cityProfessions":
            MessageLookupByLibrary.simpleMessage("Professions City"),
        "cityRental": MessageLookupByLibrary.simpleMessage("Rental City"),
        "cityServices": MessageLookupByLibrary.simpleMessage("Services City"),
        "cityTrade": MessageLookupByLibrary.simpleMessage("Trade City"),
        "clear": MessageLookupByLibrary.simpleMessage("Clear"),
        "clearFilters": MessageLookupByLibrary.simpleMessage("Clear Filters"),
        "clearSort": MessageLookupByLibrary.simpleMessage("Clear"),
        "compare": MessageLookupByLibrary.simpleMessage("Compare"),
        "compareAgain": MessageLookupByLibrary.simpleMessage("Compare Again"),
        "compareCars": MessageLookupByLibrary.simpleMessage("Compare Cars"),
        "compareLabel": MessageLookupByLibrary.simpleMessage("Compare"),
        "compareNow": MessageLookupByLibrary.simpleMessage("Compare Now"),
        "comparisonResult":
            MessageLookupByLibrary.simpleMessage("Comparison Result"),
        "completeYourProfile":
            MessageLookupByLibrary.simpleMessage("Complete Your Profile"),
        "conditionDamage": MessageLookupByLibrary.simpleMessage("Damage"),
        "conditionMotor": MessageLookupByLibrary.simpleMessage("Condition"),
        "conditionNew": MessageLookupByLibrary.simpleMessage("New"),
        "conditionUsed": MessageLookupByLibrary.simpleMessage("Used"),
        "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
        "confirmAddToTurbo": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to add this post to Turbo?"),
        "confirmButton": MessageLookupByLibrary.simpleMessage("Confirm"),
        "confirmDeleteReel": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to delete this reel?"),
        "confirmDeleteStory": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to delete this story?"),
        "confirmFeature":
            MessageLookupByLibrary.simpleMessage("Confirm Feature"),
        "confirmPassword":
            MessageLookupByLibrary.simpleMessage("Confirm Password"),
        "confirmUnfollowUser": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to unfollow this user?"),
        "confirmation": MessageLookupByLibrary.simpleMessage("Confirmation"),
        "connectionErrorWithMessage": m2,
        "contact": MessageLookupByLibrary.simpleMessage("Contact"),
        "contactInformation":
            MessageLookupByLibrary.simpleMessage("Contact Information"),
        "contactSupport":
            MessageLookupByLibrary.simpleMessage("Contact Support"),
        "contactSupportToChangePlan": MessageLookupByLibrary.simpleMessage(
            "To change your subscription plan, please contact our support team."),
        "contactUs": MessageLookupByLibrary.simpleMessage("Contact Us"),
        "conversionBody":
            MessageLookupByLibrary.simpleMessage("Conversion Body"),
        "copyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
        "copyLinkButtonCopied": MessageLookupByLibrary.simpleMessage("Copied"),
        "copyLinkButtonDefault":
            MessageLookupByLibrary.simpleMessage("Copy Link"),
        "copyLinkInfoText": MessageLookupByLibrary.simpleMessage(
            "✅ Link includes post details\n✅ Opens app directly\n✅ Safe to share anywhere"),
        "copyLinkSnackbarSuccess":
            MessageLookupByLibrary.simpleMessage("Link copied to clipboard"),
        "copyLinkSubtitleCopied":
            MessageLookupByLibrary.simpleMessage("Share this post with anyone"),
        "copyLinkSubtitleDefault":
            MessageLookupByLibrary.simpleMessage("Tap the button to copy link"),
        "copyLinkSubtitleGenerating": MessageLookupByLibrary.simpleMessage(
            "Creating secure shareable link..."),
        "copyLinkTitleCopied":
            MessageLookupByLibrary.simpleMessage("Link copied!"),
        "copyLinkTitleDefault":
            MessageLookupByLibrary.simpleMessage("Copy post link"),
        "copyLinkTitleGenerating":
            MessageLookupByLibrary.simpleMessage("Generating link..."),
        "copyright": m3,
        "country": MessageLookupByLibrary.simpleMessage("Country"),
        "coverImageHint": MessageLookupByLibrary.simpleMessage(
            "Our AI will automatically adjust this image to match the platform\'s theme"),
        "coverImageTitle": MessageLookupByLibrary.simpleMessage("Cover Image"),
        "coverageLabel": m4,
        "createAlert":
            MessageLookupByLibrary.simpleMessage("Create Offer Price"),
        "createAlertDesc": MessageLookupByLibrary.simpleMessage(
            "Get notified when a matching car is listed"),
        "cropAdjustCoverPhoto":
            MessageLookupByLibrary.simpleMessage("Adjust Cover Photo"),
        "cropAdjustPhoto": MessageLookupByLibrary.simpleMessage("Adjust Photo"),
        "cropAdjustProfilePhoto":
            MessageLookupByLibrary.simpleMessage("Adjust Profile Photo"),
        "currentBid": MessageLookupByLibrary.simpleMessage("Current Bid"),
        "currentBidNumber":
            MessageLookupByLibrary.simpleMessage("Current Bid Number"),
        "currentPrice": MessageLookupByLibrary.simpleMessage("Current Price"),
        "cylinder": MessageLookupByLibrary.simpleMessage("Cylinder"),
        "dailyLabel": MessageLookupByLibrary.simpleMessage("Daily"),
        "dailyPrice": MessageLookupByLibrary.simpleMessage("Daily Price"),
        "dailyPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("Daily price Number"),
        "damage1": MessageLookupByLibrary.simpleMessage("Damage 1"),
        "damage2": MessageLookupByLibrary.simpleMessage("Damage 2"),
        "damaroctaBusinessCities":
            MessageLookupByLibrary.simpleMessage("Damarota Business Cities:"),
        "damarota": MessageLookupByLibrary.simpleMessage("DAMAROTA"),
        "damarotaForm": MessageLookupByLibrary.simpleMessage("Damarota Form"),
        "damarotaMotorBusiness":
            MessageLookupByLibrary.simpleMessage("Damarota Motor Business"),
        "damarotaProfile":
            MessageLookupByLibrary.simpleMessage("Damarota Profile"),
        "darkMode": MessageLookupByLibrary.simpleMessage("Dark Mode"),
        "datePosting": MessageLookupByLibrary.simpleMessage("Date Posting:"),
        "delete": MessageLookupByLibrary.simpleMessage("Delete"),
        "deleteAccount": MessageLookupByLibrary.simpleMessage("Delete Account"),
        "deleteMessageConfirm": MessageLookupByLibrary.simpleMessage(
            "Are you sure you want to delete this message?"),
        "deleteMessageTitle":
            MessageLookupByLibrary.simpleMessage("Delete Message"),
        "deleteReel": MessageLookupByLibrary.simpleMessage("Delete Reel"),
        "deleteStory": MessageLookupByLibrary.simpleMessage("Delete Story"),
        "directCommunicationWithPotentialCustomers":
            MessageLookupByLibrary.simpleMessage(
                "- Direct communication with potential customers"),
        "doors": MessageLookupByLibrary.simpleMessage("Doors"),
        "downloadApp":
            MessageLookupByLibrary.simpleMessage("Download Damarota app now:"),
        "driveSystem": MessageLookupByLibrary.simpleMessage("Drive System"),
        "easyToUseAdvancedTools": MessageLookupByLibrary.simpleMessage(
            "- Easy-to-use advanced tools"),
        "edit": MessageLookupByLibrary.simpleMessage("Edit"),
        "editAbout": MessageLookupByLibrary.simpleMessage("Edit About"),
        "editPost": MessageLookupByLibrary.simpleMessage("Edit Post"),
        "editProfile": MessageLookupByLibrary.simpleMessage("Edit"),
        "editReel": MessageLookupByLibrary.simpleMessage("Edit Reel"),
        "editSocialLinks":
            MessageLookupByLibrary.simpleMessage("Edit Social Links"),
        "editStory": MessageLookupByLibrary.simpleMessage("Edit Story"),
        "effectiveExcellenceFree":
            MessageLookupByLibrary.simpleMessage("Effective Excellence - Free"),
        "elapsedDays": m5,
        "elapsedHours": m6,
        "elapsedJustNow": MessageLookupByLibrary.simpleMessage("Just now"),
        "elapsedMinutes": m7,
        "elapsedOneDay": MessageLookupByLibrary.simpleMessage("1 Day Ago"),
        "elapsedOneHour": MessageLookupByLibrary.simpleMessage("1 Hour Ago"),
        "elapsedOneMinute":
            MessageLookupByLibrary.simpleMessage("1 Minute Ago"),
        "elapsedOneSecond":
            MessageLookupByLibrary.simpleMessage("1 Second Ago"),
        "elapsedSeconds": m8,
        "engineAspirated":
            MessageLookupByLibrary.simpleMessage("Engine Aspirated"),
        "engineCapacity": MessageLookupByLibrary.simpleMessage("Engine"),
        "enjoyInteractivePackageFeatures": MessageLookupByLibrary.simpleMessage(
            "- Enjoy interactive package features"),
        "enterMaxPrice":
            MessageLookupByLibrary.simpleMessage("Please enter a max price"),
        "enterPrice": MessageLookupByLibrary.simpleMessage("Enter price"),
        "enterTitleHint": MessageLookupByLibrary.simpleMessage("Enter title"),
        "errFailedToLoadSavedPosts":
            MessageLookupByLibrary.simpleMessage("Failed to load saved posts"),
        "errFeaturePostFailed":
            MessageLookupByLibrary.simpleMessage("Failed to feature post"),
        "errFeaturingUnexpected": MessageLookupByLibrary.simpleMessage(
            "An error occurred while featuring"),
        "errFetchPostsFailed": m9,
        "errNetworkError":
            MessageLookupByLibrary.simpleMessage("Network error occurred"),
        "errNoTodayMotorsFound": MessageLookupByLibrary.simpleMessage(
            "No posts found for today\'s motors."),
        "errNoTodayMotorsOffline": MessageLookupByLibrary.simpleMessage(
            "No today motors available offline."),
        "errRefreshFailedGeneric":
            MessageLookupByLibrary.simpleMessage("Failed to refresh post"),
        "errRefreshOnce24h": MessageLookupByLibrary.simpleMessage(
            "You can only refresh once every 24 hours"),
        "errUnexpectedOccurred": MessageLookupByLibrary.simpleMessage(
            "An unexpected error occurred"),
        "errUnexpectedWithDetail": m10,
        "errorSharing": MessageLookupByLibrary.simpleMessage("Error sharing"),
        "errorWithMessage": m11,
        "exploreBusinessCitiesInOurCommunityDamarota":
            MessageLookupByLibrary.simpleMessage(
                "Explore Business Cities In Our Community Damarota"),
        "exploreMotorWorldDamarota": MessageLookupByLibrary.simpleMessage(
            "Explore Motor World In Our Community Damarota"),
        "exportPrice": MessageLookupByLibrary.simpleMessage("Export Price"),
        "exportPriceNumber":
            MessageLookupByLibrary.simpleMessage("Export Price Number"),
        "exportPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("Export Price Number"),
        "exportToSelectCountries": MessageLookupByLibrary.simpleMessage(
            "Export To (Select Countries)"),
        "exportToSelectCountriesLabel": MessageLookupByLibrary.simpleMessage(
            "Export To (Select Countries)"),
        "extColor": MessageLookupByLibrary.simpleMessage("Ext. Color"),
        "exteriorColor": MessageLookupByLibrary.simpleMessage("Exterior Color"),
        "facebook": MessageLookupByLibrary.simpleMessage("Facebook"),
        "failedToAddPostToSold": MessageLookupByLibrary.simpleMessage(
            "Failed to add this post to sold"),
        "failedToAddToTurbo": MessageLookupByLibrary.simpleMessage(
            "Failed to add the post to Turbo."),
        "failedToCaptureReceipt":
            MessageLookupByLibrary.simpleMessage("Failed to capture receipt"),
        "failedToCreateAlert":
            MessageLookupByLibrary.simpleMessage("Failed to create alert"),
        "failedToLoadChats":
            MessageLookupByLibrary.simpleMessage("Failed to load chats"),
        "failedToLoadMessages":
            MessageLookupByLibrary.simpleMessage("Failed to load messages"),
        "failedToLoadPost": MessageLookupByLibrary.simpleMessage(
            "Couldn\'t load this post. Please try again."),
        "failedToLoadSoldPosts":
            MessageLookupByLibrary.simpleMessage("Failed to load sold posts"),
        "failedToMoveToSold": MessageLookupByLibrary.simpleMessage(
            "Failed to move the post to sold"),
        "failedToRestoreFromSold": MessageLookupByLibrary.simpleMessage(
            "Failed to restore the post from sold"),
        "failedToShareReceiptPdf":
            MessageLookupByLibrary.simpleMessage("Failed to share receipt PDF"),
        "featureComingSoon": MessageLookupByLibrary.simpleMessage(
            "This feature is coming soon!"),
        "featureOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "You can only feature once every 24 hours"),
        "featurePostTitle":
            MessageLookupByLibrary.simpleMessage("Feature Post"),
        "featureThisPost24Hours": MessageLookupByLibrary.simpleMessage(
            "Feature this post for 24 hours?"),
        "featuredBadge": MessageLookupByLibrary.simpleMessage("Featured"),
        "fetchCategoryFailed":
            MessageLookupByLibrary.simpleMessage("Failed to fetch category"),
        "fieldTitleLabel": MessageLookupByLibrary.simpleMessage("Title"),
        "filterLabel": MessageLookupByLibrary.simpleMessage("Filter"),
        "filteredLabel": m12,
        "flashNoLongerAvailable": MessageLookupByLibrary.simpleMessage(
            "This flash is no longer available"),
        "flashs": MessageLookupByLibrary.simpleMessage("Flashs"),
        "follow": MessageLookupByLibrary.simpleMessage("Follow"),
        "followBack": MessageLookupByLibrary.simpleMessage("Follow Back"),
        "followerCountLabel": MessageLookupByLibrary.simpleMessage("Follower"),
        "followerProfile":
            MessageLookupByLibrary.simpleMessage("Follower Profile"),
        "followers": MessageLookupByLibrary.simpleMessage("Followers"),
        "followersTab": MessageLookupByLibrary.simpleMessage("Followers"),
        "followersWithCount": m13,
        "following": MessageLookupByLibrary.simpleMessage("Following"),
        "followingTab": MessageLookupByLibrary.simpleMessage("Following"),
        "footerActivateReceiptFirst": MessageLookupByLibrary.simpleMessage(
            "You have to activate the receipt first."),
        "footerCannotModifyContract": MessageLookupByLibrary.simpleMessage(
            "You cannot modify the contract because it has already been submitted or approved."),
        "footerCannotModifyReceipt": MessageLookupByLibrary.simpleMessage(
            "You cannot modify the receipt because it has already been submitted or approved."),
        "footerContract":
            MessageLookupByLibrary.simpleMessage("package Contract"),
        "footerIdCopy": MessageLookupByLibrary.simpleMessage("ID Copy"),
        "footerNotAllowedUploadContract": MessageLookupByLibrary.simpleMessage(
            "You are not allowed to upload Contract Image."),
        "footerNotAllowedUploadIDCopy": MessageLookupByLibrary.simpleMessage(
            "You are not allowed to upload ID Copy."),
        "footerNotAllowedUploadReceipt": MessageLookupByLibrary.simpleMessage(
            "You are not allowed to upload Receipt Image."),
        "footerNotAllowedUploadTradeLicense":
            MessageLookupByLibrary.simpleMessage(
                "You are not allowed to upload Trade License."),
        "footerReceipt":
            MessageLookupByLibrary.simpleMessage("Receipt voucher"),
        "footerSubscriptionCopy":
            MessageLookupByLibrary.simpleMessage("Subscription\nCopy"),
        "footerTradeLicense":
            MessageLookupByLibrary.simpleMessage("Trade License"),
        "footerVerification":
            MessageLookupByLibrary.simpleMessage("Verification"),
        "footerWaitingApproval":
            MessageLookupByLibrary.simpleMessage("Waiting Approval"),
        "forInquiriesDirectContact": MessageLookupByLibrary.simpleMessage(
            "Chat with us directly on WhatsApp"),
        "forSeriousIndividualOwners": MessageLookupByLibrary.simpleMessage(
            "- For serious individual owners"),
        "forgetPassword":
            MessageLookupByLibrary.simpleMessage("Forget Password"),
        "friends": MessageLookupByLibrary.simpleMessage("Friends"),
        "friendsTab": MessageLookupByLibrary.simpleMessage("Friends"),
        "fromLabel": MessageLookupByLibrary.simpleMessage("From"),
        "fromYearLessOrEqualToYear": MessageLookupByLibrary.simpleMessage(
            "From year must be less than or equal to To year."),
        "fromYearMustBeBetween": m14,
        "fromYourProfile": m15,
        "fuel": MessageLookupByLibrary.simpleMessage("Fuel"),
        "getAllInteractivePackageFeatures":
            MessageLookupByLibrary.simpleMessage(
                "- Get all interactive package features"),
        "getStarted": MessageLookupByLibrary.simpleMessage("Get Started"),
        "go": MessageLookupByLibrary.simpleMessage("GO"),
        "goToProfile": MessageLookupByLibrary.simpleMessage("Go to Profile"),
        "grid": MessageLookupByLibrary.simpleMessage("Grid"),
        "haveOurCommunityAtYourFingertipsWithDamarotaAppAvailableForFreeOnAndroidAndApple":
            MessageLookupByLibrary.simpleMessage(
                "Have our community at your fingertips with Damarota app.\navailable for free on Android and Apple."),
        "hayakom": MessageLookupByLibrary.simpleMessage(
            "حَيَّاكُم في عالم السيارات | Hayakom In Motor World"),
        "hello": MessageLookupByLibrary.simpleMessage("Hello"),
        "heyPleaseVisitMyProfile": MessageLookupByLibrary.simpleMessage(
            "Hey! Please visit my profile."),
        "hideDetails": MessageLookupByLibrary.simpleMessage("Hide Details"),
        "highToLow": MessageLookupByLibrary.simpleMessage("High to Low"),
        "highlightsInformation":
            MessageLookupByLibrary.simpleMessage("Highlights Information"),
        "highlightsInformationLabel":
            MessageLookupByLibrary.simpleMessage("Highlights Information"),
        "idealForTradersWithMobileOrFixedLocations":
            MessageLookupByLibrary.simpleMessage(
                "- Ideal for traders with mobile or fixed locations"),
        "ifYouHaveAnyQuestionsAboutOurPrivacyPracticesFeelFreeToContactUsThroughTheSupportSectionInTheApp":
            MessageLookupByLibrary.simpleMessage(
                "If you have any questions about our privacy practices, feel free to contact us through the support section in the app."),
        "imageTooLargeError": MessageLookupByLibrary.simpleMessage(
            "Image is too large. Please select an image smaller than 10MB"),
        "imagesMin3": MessageLookupByLibrary.simpleMessage("Images (min 3)"),
        "instagram": MessageLookupByLibrary.simpleMessage("Instagram"),
        "intColor": MessageLookupByLibrary.simpleMessage("Int. Color"),
        "integratedBusinessSolutionsPackageAnnualCoFounderPartnerMembership":
            MessageLookupByLibrary.simpleMessage(
                "- Integrated Business Solutions Package - Annual \'Co-Founder Partner\' membership"),
        "integratedSolution1AEDUnlimited": MessageLookupByLibrary.simpleMessage(
            "Integrated Solution - 1 AED Unlimited"),
        "interiorColor": MessageLookupByLibrary.simpleMessage("Interior Color"),
        "invalidNumber": MessageLookupByLibrary.simpleMessage("Invalid number"),
        "invalidWhatsAppNumberMsg":
            MessageLookupByLibrary.simpleMessage("Invalid WhatsApp Number"),
        "iphone": MessageLookupByLibrary.simpleMessage("iPhone"),
        "keys": MessageLookupByLibrary.simpleMessage("Keys"),
        "kiloMetres": MessageLookupByLibrary.simpleMessage("KiloMetres:"),
        "kilometresMiles":
            MessageLookupByLibrary.simpleMessage("Kilometres / Miles"),
        "labelBeeps": MessageLookupByLibrary.simpleMessage("Beeps"),
        "labelCalls": MessageLookupByLibrary.simpleMessage("Calls"),
        "labelFollowerOfFollowing":
            MessageLookupByLibrary.simpleMessage("Follower of Following"),
        "labelFollowers": MessageLookupByLibrary.simpleMessage("Followers"),
        "labelLikes": MessageLookupByLibrary.simpleMessage("Likes"),
        "labelPosts": MessageLookupByLibrary.simpleMessage("Posts"),
        "labelRatings": MessageLookupByLibrary.simpleMessage("Ratings"),
        "labelReports": MessageLookupByLibrary.simpleMessage("Reports"),
        "labelSaves": MessageLookupByLibrary.simpleMessage("Saves"),
        "labelSends": MessageLookupByLibrary.simpleMessage("Sends"),
        "labelShares": MessageLookupByLibrary.simpleMessage("Shares"),
        "labelSubscribers": MessageLookupByLibrary.simpleMessage("Subscribers"),
        "labelTurbos": MessageLookupByLibrary.simpleMessage("Turbos"),
        "labelViews": MessageLookupByLibrary.simpleMessage("Views"),
        "labelVisitors": MessageLookupByLibrary.simpleMessage("Visitors"),
        "letsGoButton": MessageLookupByLibrary.simpleMessage("Let\'s Go"),
        "like": MessageLookupByLibrary.simpleMessage("Like"),
        "link": MessageLookupByLibrary.simpleMessage("Link"),
        "listeningSpeakNow":
            MessageLookupByLibrary.simpleMessage("Listening... speak now"),
        "litters": MessageLookupByLibrary.simpleMessage("Litters"),
        "loadingDots": MessageLookupByLibrary.simpleMessage("Loading..."),
        "locationAbuDhabi": MessageLookupByLibrary.simpleMessage("Abu Dhabi"),
        "locationAjman": MessageLookupByLibrary.simpleMessage("Ajman"),
        "locationAlAin": MessageLookupByLibrary.simpleMessage("Al Ain"),
        "locationDubai": MessageLookupByLibrary.simpleMessage("Dubai"),
        "locationFeaturePending": MessageLookupByLibrary.simpleMessage(
            "Location sharing needs backend endpoint"),
        "locationFujairah": MessageLookupByLibrary.simpleMessage("Fujairah"),
        "locationMaps":
            MessageLookupByLibrary.simpleMessage("Location on Maps"),
        "locationMotor": MessageLookupByLibrary.simpleMessage("Location motor"),
        "locationMotorLabel":
            MessageLookupByLibrary.simpleMessage("Location motor"),
        "locationRAK": MessageLookupByLibrary.simpleMessage("RAK"),
        "locationSavedSuccess":
            MessageLookupByLibrary.simpleMessage("Location saved successfully"),
        "locationShared":
            MessageLookupByLibrary.simpleMessage("Location shared"),
        "locationSharjah": MessageLookupByLibrary.simpleMessage("Sharjah"),
        "locationUAQ": MessageLookupByLibrary.simpleMessage("UAQ"),
        "logIn": MessageLookupByLibrary.simpleMessage("Log in"),
        "logOut": MessageLookupByLibrary.simpleMessage("Log Out"),
        "loginAMember": MessageLookupByLibrary.simpleMessage("Login a Member"),
        "loginNowOrBecomeMember": MessageLookupByLibrary.simpleMessage(
            "Login Now or Become a Member"),
        "loginRequiredMessage": MessageLookupByLibrary.simpleMessage(
            "To benefit from the services of Damarota and request assistance, you must create an account with us."),
        "logout": MessageLookupByLibrary.simpleMessage("Logout"),
        "lossType": MessageLookupByLibrary.simpleMessage("Loss Type"),
        "lowToHigh": MessageLookupByLibrary.simpleMessage("Low to High"),
        "manageProfileFromSettings": MessageLookupByLibrary.simpleMessage(
            "You can manage your profile from the settings"),
        "mawatr": MessageLookupByLibrary.simpleMessage("MAWATR"),
        "maxImagesHint": MessageLookupByLibrary.simpleMessage(
            "You can upload up to 10 images."),
        "maxImagesLimit": MessageLookupByLibrary.simpleMessage(
            "You can select up to 10 images"),
        "maxPrice": MessageLookupByLibrary.simpleMessage("Max Price"),
        "maxPriceAed": MessageLookupByLibrary.simpleMessage("Max Price (AED)"),
        "microphonePermissionRequired": MessageLookupByLibrary.simpleMessage(
            "Microphone permission required"),
        "mileage": MessageLookupByLibrary.simpleMessage("Mileage"),
        "minImagesNote": MessageLookupByLibrary.simpleMessage(
            "Minimum 2 images in total, including the main image"),
        "minPrice": MessageLookupByLibrary.simpleMessage("Min Price"),
        "missingFieldsWithList": m16,
        "modelYear": MessageLookupByLibrary.simpleMessage("Model Year"),
        "month": MessageLookupByLibrary.simpleMessage("Month"),
        "monthlyPrice": MessageLookupByLibrary.simpleMessage("Monthly Price"),
        "monthlyPriceLabel":
            MessageLookupByLibrary.simpleMessage("Monthly Price"),
        "monthlyPriceNumber":
            MessageLookupByLibrary.simpleMessage("Monthly Price Number"),
        "monthlyPriceNumberHint":
            MessageLookupByLibrary.simpleMessage("Monthly Price Number"),
        "monthlySuffix": m17,
        "motor": MessageLookupByLibrary.simpleMessage("MOTOR"),
        "motorWorld": MessageLookupByLibrary.simpleMessage("Motor World"),
        "mustBeGreaterOrEqual": m18,
        "mustBeLessOrEqual": m19,
        "mustEnterField": m20,
        "nameOfImage":
            MessageLookupByLibrary.simpleMessage("name of the image"),
        "negotiation": MessageLookupByLibrary.simpleMessage("Negotiation"),
        "newToOld": MessageLookupByLibrary.simpleMessage("New to Old"),
        "next": MessageLookupByLibrary.simpleMessage("Next"),
        "noAboutTextProvided":
            MessageLookupByLibrary.simpleMessage("No about text provided."),
        "noCarMakesAvailable":
            MessageLookupByLibrary.simpleMessage("No car makes available."),
        "noCarModelsAvailable":
            MessageLookupByLibrary.simpleMessage("No car models available."),
        "noCarTrimsAvailable":
            MessageLookupByLibrary.simpleMessage("No car trims available."),
        "noConversationsYet":
            MessageLookupByLibrary.simpleMessage("No conversations yet"),
        "noData": MessageLookupByLibrary.simpleMessage("No Data"),
        "noDataAvailable":
            MessageLookupByLibrary.simpleMessage("No data available"),
        "noFlashsFound":
            MessageLookupByLibrary.simpleMessage("No flashs found"),
        "noFollowersFound":
            MessageLookupByLibrary.simpleMessage("No followers found"),
        "noFollowingFound":
            MessageLookupByLibrary.simpleMessage("No following found"),
        "noFriendsFound":
            MessageLookupByLibrary.simpleMessage("No friends found"),
        "noMotorsAvailableToday":
            MessageLookupByLibrary.simpleMessage("No motors available today"),
        "noNeedForIntermediariesToBoostYourAdVisibility":
            MessageLookupByLibrary.simpleMessage(
                "- No need for intermediaries to boost your ad visibility"),
        "noNotificationsYet":
            MessageLookupByLibrary.simpleMessage("No Notifications yet"),
        "noPostsAvailable":
            MessageLookupByLibrary.simpleMessage("No Posts Available"),
        "noPostsFound": MessageLookupByLibrary.simpleMessage("No posts found"),
        "noPostsFoundTurbo":
            MessageLookupByLibrary.simpleMessage("No posts found"),
        "noReelsAvailable":
            MessageLookupByLibrary.simpleMessage("No reels available."),
        "noResultsFound":
            MessageLookupByLibrary.simpleMessage("No results found"),
        "noResultsToShow":
            MessageLookupByLibrary.simpleMessage("No results to show"),
        "noSavedPostsFound":
            MessageLookupByLibrary.simpleMessage("No saved posts found"),
        "noSocialLinksProvided":
            MessageLookupByLibrary.simpleMessage("No social links added yet"),
        "noSoldPostsFound":
            MessageLookupByLibrary.simpleMessage("No sold posts found"),
        "noStoriesYet": MessageLookupByLibrary.simpleMessage("No stories yet."),
        "noTodayMotorsFound":
            MessageLookupByLibrary.simpleMessage("No today motors found"),
        "noUnreadNotifications":
            MessageLookupByLibrary.simpleMessage("No Unread Notifications"),
        "nonCashAddPrice": MessageLookupByLibrary.simpleMessage("Typing..."),
        "nonCashAskUs": MessageLookupByLibrary.simpleMessage("Ask us"),
        "notAvailable": MessageLookupByLibrary.simpleMessage("N/A"),
        "notNegotiation":
            MessageLookupByLibrary.simpleMessage("Not Negotiation"),
        "notification": MessageLookupByLibrary.simpleMessage("Notification"),
        "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
        "notificationsWillAppearHere": MessageLookupByLibrary.simpleMessage(
            "Notifications will appear here"),
        "number": MessageLookupByLibrary.simpleMessage("Number"),
        "offerPrice": MessageLookupByLibrary.simpleMessage("Offer Price"),
        "offline": MessageLookupByLibrary.simpleMessage("Offline"),
        "oldToNew": MessageLookupByLibrary.simpleMessage("Old to New"),
        "oneAEDPerDayForAYear":
            MessageLookupByLibrary.simpleMessage("- 1 AED per day for a year"),
        "onlineNow": MessageLookupByLibrary.simpleMessage("Online now"),
        "openWhatsapp": MessageLookupByLibrary.simpleMessage("Open WhatsApp"),
        "optional": MessageLookupByLibrary.simpleMessage("optional"),
        "ourDigitalHubSpecializesInAutomotiveBusinessInTheGulfAndMiddleEast":
            MessageLookupByLibrary.simpleMessage(
                "Our digital hub specializes in automotive business in the Gulf and Middle East, starting from competitive Dubai and across the UAE."),
        "ourPlatformConnectsVisitorsAndPotentialCustomersWithIndividualSubscribersAndBusinesses":
            MessageLookupByLibrary.simpleMessage(
                "Our platform connects visitors and potential customers with individual subscribers and businesses, enabling buying and selling with easy, advanced, and targeted search tools."),
        "password": MessageLookupByLibrary.simpleMessage("Password"),
        "paymentMethod": MessageLookupByLibrary.simpleMessage("Payment Method"),
        "paymentMethodBankLoan":
            MessageLookupByLibrary.simpleMessage("Bank Loan"),
        "paymentMethodBankTransfer":
            MessageLookupByLibrary.simpleMessage("Bank Transfer"),
        "paymentMethodCash":
            MessageLookupByLibrary.simpleMessage("Cash Payment"),
        "paymentMethodCashAndBankLoan":
            MessageLookupByLibrary.simpleMessage("Cash Payment & Bank Loan"),
        "paymentMethodPersonalCheques":
            MessageLookupByLibrary.simpleMessage("Personal Cheques"),
        "perfectForShowroomsAuctionsAndCompanies":
            MessageLookupByLibrary.simpleMessage(
                "- Perfect for showrooms, auctions, and companies"),
        "phone": MessageLookupByLibrary.simpleMessage("Phone"),
        "phoneAuthCodeExpiredResend": MessageLookupByLibrary.simpleMessage(
            "Code expired. You can resend now."),
        "phoneAuthCodeIncorrect":
            MessageLookupByLibrary.simpleMessage("The code is incorrect"),
        "phoneAuthCompleteVerificationFirst":
            MessageLookupByLibrary.simpleMessage(
                "Please complete verification first"),
        "phoneAuthEnterYourEmail":
            MessageLookupByLibrary.simpleMessage("Enter your Email"),
        "phoneAuthFailedToSendOtp": MessageLookupByLibrary.simpleMessage(
            "Failed to send OTP. Please try again"),
        "phoneAuthInvalidOtpTryAgain": MessageLookupByLibrary.simpleMessage(
            "Invalid OTP. Please try again"),
        "phoneAuthMaxAttemptsExceeded": MessageLookupByLibrary.simpleMessage(
            "Maximum verification attempts exceeded. Please wait one minute."),
        "phoneAuthOtpSent":
            MessageLookupByLibrary.simpleMessage("OTP has been sent"),
        "phoneAuthOtpSentToEmail":
            MessageLookupByLibrary.simpleMessage("OTP sent to your email"),
        "phoneAuthOtpVerifiedSuccess":
            MessageLookupByLibrary.simpleMessage("OTP verified successfully"),
        "phoneAuthPhoneNumber":
            MessageLookupByLibrary.simpleMessage("Phone Number"),
        "phoneAuthPleaseEnterEmail":
            MessageLookupByLibrary.simpleMessage("Please enter your email"),
        "phoneAuthPleaseEnterValidPhone": MessageLookupByLibrary.simpleMessage(
            "Please enter a valid phone number"),
        "phoneAuthPleaseEnterValidWhatsPhone":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid WhatsApp number"),
        "phoneAuthPleaseSendOtpFirst":
            MessageLookupByLibrary.simpleMessage("Please send OTP first"),
        "phoneAuthResendInSeconds": m21,
        "phoneAuthResendOtp":
            MessageLookupByLibrary.simpleMessage("Resend OTP"),
        "phoneAuthSendOtp": MessageLookupByLibrary.simpleMessage("Send Code"),
        "phoneNumber": MessageLookupByLibrary.simpleMessage("Phone Number"),
        "platformCommunityTitle":
            MessageLookupByLibrary.simpleMessage("Platform Community"),
        "platformName":
            MessageLookupByLibrary.simpleMessage("Platform (e.g. Facebook)"),
        "pleaseAddAboutBeforePosting": MessageLookupByLibrary.simpleMessage(
            "Please add your About information before posting. You\'ll be redirected to your profile."),
        "pleaseEnterAmount":
            MessageLookupByLibrary.simpleMessage("Please enter amount"),
        "pleaseEnterCurrentBidAmount": MessageLookupByLibrary.simpleMessage(
            "Please enter current bid amount"),
        "pleaseEnterExportPrice":
            MessageLookupByLibrary.simpleMessage("Please enter export price"),
        "pleaseEnterMonthlyPrice":
            MessageLookupByLibrary.simpleMessage("Please enter monthly price"),
        "pleaseEnterNumericYears": MessageLookupByLibrary.simpleMessage(
            "Please enter numeric year values."),
        "pleaseEnterSellingPrice":
            MessageLookupByLibrary.simpleMessage("Please enter selling price"),
        "pleaseEnterValidExportPrice": MessageLookupByLibrary.simpleMessage(
            "Please enter a valid Export Price"),
        "pleaseEnterValidPrice":
            MessageLookupByLibrary.simpleMessage("Please enter a valid Price"),
        "pleaseEnterYourPassword":
            MessageLookupByLibrary.simpleMessage("Please enter your password"),
        "pleaseFillAllFields":
            MessageLookupByLibrary.simpleMessage("Please fill all fields."),
        "pleaseSelectAtLeastOneCategory": MessageLookupByLibrary.simpleMessage(
            "Please select at least one category"),
        "pleaseSelectAtLeastOneMotorWorld":
            MessageLookupByLibrary.simpleMessage(
                "Please select at least one Motor World"),
        "pleaseSelectAtLeastOneOption": MessageLookupByLibrary.simpleMessage(
            "Please select at least one option"),
        "pleaseSelectBusinessCity":
            MessageLookupByLibrary.simpleMessage("Please select Business City"),
        "pleaseSelectBusinessGate":
            MessageLookupByLibrary.simpleMessage("Please select Business gate"),
        "pleaseSelectCarModel":
            MessageLookupByLibrary.simpleMessage("Please select a car model"),
        "pleaseSelectCarTrim":
            MessageLookupByLibrary.simpleMessage("Please select a car trim"),
        "pleaseSelectCity":
            MessageLookupByLibrary.simpleMessage("Please select a city"),
        "pleaseSelectFuelType":
            MessageLookupByLibrary.simpleMessage("Please select fuel type"),
        "pleaseSelectModelYear":
            MessageLookupByLibrary.simpleMessage("Please select model year"),
        "postAddedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Post added successfully"),
        "postAddedToSoldSuccess": MessageLookupByLibrary.simpleMessage(
            "Post added to sold successfully!"),
        "postAds": MessageLookupByLibrary.simpleMessage("Post Ads"),
        "postAdsWithUnlimitedPermissions": MessageLookupByLibrary.simpleMessage(
            "- Post ads with unlimited permissions"),
        "postAlertEdit": MessageLookupByLibrary.simpleMessage("Edit"),
        "postAlertEditYourPost":
            MessageLookupByLibrary.simpleMessage("Edit your post"),
        "postAlertFeature": MessageLookupByLibrary.simpleMessage("Feature"),
        "postAlertFeatureOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "You can only feature once every 24 hours"),
        "postAlertFeatureYourPost":
            MessageLookupByLibrary.simpleMessage("Feature your post"),
        "postAlertPostAlreadyFeatured":
            MessageLookupByLibrary.simpleMessage("Post Already Featured"),
        "postAlertRe3freshYourPost":
            MessageLookupByLibrary.simpleMessage("Refresh your post"),
        "postAlertRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
        "postAlertRefreshOnce24Hours": MessageLookupByLibrary.simpleMessage(
            "You can only refresh once every 24 hours"),
        "postAlertRefreshYourPost":
            MessageLookupByLibrary.simpleMessage("Refresh your post"),
        "postAlertSoldActionWillDelete": MessageLookupByLibrary.simpleMessage(
            "This action will delete the post"),
        "postAlertSoldDeletePost":
            MessageLookupByLibrary.simpleMessage("Sold (delete post)"),
        "postAlreadyFeatured":
            MessageLookupByLibrary.simpleMessage("Post Already Featured"),
        "postAlreadyInTurbo": MessageLookupByLibrary.simpleMessage(
            "This post is already in Turbo and hasn\'t expired yet."),
        "postNotEligibleForTurbo": MessageLookupByLibrary.simpleMessage(
            "The post was not found or is not eligible for Turbo."),
        "postRemovedFromSoldSuccess": MessageLookupByLibrary.simpleMessage(
            "Post successfully restored from sold!"),
        "postTypeLabel": MessageLookupByLibrary.simpleMessage("Post type"),
        "postUnlimitedAds":
            MessageLookupByLibrary.simpleMessage("- Post unlimited ads"),
        "postUpdatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Post updated successfully"),
        "postsTab": MessageLookupByLibrary.simpleMessage("post"),
        "preferredSize": MessageLookupByLibrary.simpleMessage(
            "Preferred size: 1200 × 800 px (landscape)"),
        "price": MessageLookupByLibrary.simpleMessage("Price:"),
        "priceEvaluation":
            MessageLookupByLibrary.simpleMessage("Price Evaluation"),
        "priceInformation":
            MessageLookupByLibrary.simpleMessage("Price Information"),
        "priceLocation":
            MessageLookupByLibrary.simpleMessage("Price & Location"),
        "priceOnRequest":
            MessageLookupByLibrary.simpleMessage("Price on Request"),
        "priceOptionAsking": MessageLookupByLibrary.simpleMessage("Asking"),
        "priceOptionTyping": MessageLookupByLibrary.simpleMessage("Typing..."),
        "pricePlaceholder": MessageLookupByLibrary.simpleMessage("e.g. 150000"),
        "priceRequired": MessageLookupByLibrary.simpleMessage("Required"),
        "primaryDamages":
            MessageLookupByLibrary.simpleMessage("Primary Damages"),
        "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
        "professionalReachFree":
            MessageLookupByLibrary.simpleMessage("Professional Reach - Free"),
        "profileAge": MessageLookupByLibrary.simpleMessage("Age"),
        "profileArabicFirstName":
            MessageLookupByLibrary.simpleMessage("Arabic First Name"),
        "profileArabicLastName":
            MessageLookupByLibrary.simpleMessage("Arabic Last Name"),
        "profileBusinessCountry":
            MessageLookupByLibrary.simpleMessage("Business Country"),
        "profileBusinessZone":
            MessageLookupByLibrary.simpleMessage("Business Zone"),
        "profileCantRemoveIDCopy": MessageLookupByLibrary.simpleMessage(
            "You can\'t remove ID Copy without uploading a replacement"),
        "profileCantRemoveImageWithoutReplacement": m22,
        "profileCantRemoveTradeLicense": MessageLookupByLibrary.simpleMessage(
            "You can\'t remove Trade License without uploading a replacement"),
        "profileCityLife": MessageLookupByLibrary.simpleMessage("City Life"),
        "profileContinue": MessageLookupByLibrary.simpleMessage("Continue"),
        "profileCountryLife":
            MessageLookupByLibrary.simpleMessage("Country Life"),
        "profileCoverPhoto":
            MessageLookupByLibrary.simpleMessage("Cover Photo"),
        "profileEnFirstName":
            MessageLookupByLibrary.simpleMessage("En First Name"),
        "profileEnLastName":
            MessageLookupByLibrary.simpleMessage("En Last Name"),
        "profileEnglishFirstNameCapital": MessageLookupByLibrary.simpleMessage(
            "English first name must start with a capital letter"),
        "profileEnglishLastNameCapital": MessageLookupByLibrary.simpleMessage(
            "English last name must start with a capital letter"),
        "profileFirstNameCapital": MessageLookupByLibrary.simpleMessage(
            "First name must start with capital letter"),
        "profileGender": MessageLookupByLibrary.simpleMessage("Gender"),
        "profileGetMyLocation":
            MessageLookupByLibrary.simpleMessage("Get My location"),
        "profileGmailAccount":
            MessageLookupByLibrary.simpleMessage("Gmail Account"),
        "profileLastNameCapital": MessageLookupByLibrary.simpleMessage(
            "Last name must start with capital letter"),
        "profileLocationSavedSuccess":
            MessageLookupByLibrary.simpleMessage("Location saved successfully"),
        "profileLogoPhoto":
            MessageLookupByLibrary.simpleMessage("profile Photo"),
        "profileMobileNumber":
            MessageLookupByLibrary.simpleMessage("Mobile Number"),
        "profileMotorWorld":
            MessageLookupByLibrary.simpleMessage("Motor world"),
        "profileMustProvideTradeLicenseOrID":
            MessageLookupByLibrary.simpleMessage(
                "You must provide at least Trade License or ID Copy"),
        "profileNationality":
            MessageLookupByLibrary.simpleMessage("Nationality"),
        "profileOptionalImageMessage": m23,
        "profileOptionalImageTitle": m24,
        "profilePhone": MessageLookupByLibrary.simpleMessage("Phone"),
        "profilePleaseAddLocation":
            MessageLookupByLibrary.simpleMessage("Please add your location"),
        "profilePleaseAddPhoto":
            MessageLookupByLibrary.simpleMessage("Please add photo"),
        "profilePleaseEnterArabicFirstName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter Arabic first name"),
        "profilePleaseEnterEmail":
            MessageLookupByLibrary.simpleMessage("Please enter email"),
        "profilePleaseEnterEnglishFirstName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter English first name"),
        "profilePleaseEnterEnglishLastName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter English last name"),
        "profilePleaseEnterFirstNameArabic":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a first name Arabic"),
        "profilePleaseEnterLastNameArabic":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a last Name Arabic"),
        "profilePleaseEnterPhoneNumber":
            MessageLookupByLibrary.simpleMessage("Please enter phone number"),
        "profilePleaseEnterUsername":
            MessageLookupByLibrary.simpleMessage("Please enter username"),
        "profilePleaseEnterValidEmail":
            MessageLookupByLibrary.simpleMessage("Please enter a valid email"),
        "profilePleaseEnterValidFirstName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid first name"),
        "profilePleaseEnterValidGmailAccount":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid Gmail Account"),
        "profilePleaseEnterValidLastName": MessageLookupByLibrary.simpleMessage(
            "Please enter a valid last name"),
        "profilePleaseEnterValidShopNumber":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid ShowNumber"),
        "profilePleaseEnterValidUsername": MessageLookupByLibrary.simpleMessage(
            "Please enter a valid username"),
        "profilePleaseEnterWhatsAppNumber":
            MessageLookupByLibrary.simpleMessage(
                "Please enter WhatsApp number"),
        "profilePleaseFillRequiredFields": MessageLookupByLibrary.simpleMessage(
            "Please fill in all required fields"),
        "profilePleaseSelectAge":
            MessageLookupByLibrary.simpleMessage("Please select age"),
        "profilePleaseSelectCity":
            MessageLookupByLibrary.simpleMessage("Please select city"),
        "profilePleaseSelectCountry":
            MessageLookupByLibrary.simpleMessage("Please select country"),
        "profilePleaseSelectGender":
            MessageLookupByLibrary.simpleMessage("Please select gender"),
        "profilePleaseSelectNationality":
            MessageLookupByLibrary.simpleMessage("Please select nationality"),
        "profileSelectMotorWorld":
            MessageLookupByLibrary.simpleMessage("Select Motor World"),
        "profileShopNumber":
            MessageLookupByLibrary.simpleMessage("Shop Number"),
        "profileSubscriberType":
            MessageLookupByLibrary.simpleMessage("Subscriber type"),
        "profileTradeLicenseRequired": MessageLookupByLibrary.simpleMessage(
            "Trade License is required for this account type"),
        "profileUpdate": MessageLookupByLibrary.simpleMessage("Update"),
        "profileUpdatingProfile":
            MessageLookupByLibrary.simpleMessage("Updating profile..."),
        "profileUserName": MessageLookupByLibrary.simpleMessage("UserName"),
        "profileUserNameAtDamarota":
            MessageLookupByLibrary.simpleMessage("UserName@damarota.com"),
        "profileVerificationLabel":
            MessageLookupByLibrary.simpleMessage("(verification)"),
        "readAll": MessageLookupByLibrary.simpleMessage("Read all"),
        "receiptPdfShareText":
            MessageLookupByLibrary.simpleMessage("Receipt PDF"),
        "receiptPreviewNotReady":
            MessageLookupByLibrary.simpleMessage("Receipt preview not ready"),
        "recordFromCamera":
            MessageLookupByLibrary.simpleMessage("Record from Camera"),
        "refundForLackOfEngagement": MessageLookupByLibrary.simpleMessage(
            "- Refund for lack of engagement"),
        "regionalSpecs": MessageLookupByLibrary.simpleMessage("Regional Specs"),
        "registerArabicLastTradeName":
            MessageLookupByLibrary.simpleMessage("Arabic Last Trade Name"),
        "registerArabicTradeName":
            MessageLookupByLibrary.simpleMessage("Arabic Trade Name"),
        "registerCoverImage":
            MessageLookupByLibrary.simpleMessage("Cover Image"),
        "registerEnTradeName":
            MessageLookupByLibrary.simpleMessage("En Trade Name"),
        "registerFailedToAcquireLocation":
            MessageLookupByLibrary.simpleMessage("Failed to acquire location"),
        "registerLocationAcquiredSuccess": MessageLookupByLibrary.simpleMessage(
            "Location acquired successfully"),
        "registerPasswordMinLength": MessageLookupByLibrary.simpleMessage(
            "Password must be at least 8 characters long"),
        "registerPleaseEnterEnFirstName": MessageLookupByLibrary.simpleMessage(
            "Please enter a first name in English"),
        "registerPleaseEnterEnLastName": MessageLookupByLibrary.simpleMessage(
            "Please enter a last name in English"),
        "registerPleaseEnterValidArFirstName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid Ar First Name"),
        "registerPleaseEnterValidArLastName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid Ar Last Name"),
        "registerPleaseEnterValidEnFirstName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid En First Name"),
        "registerPleaseEnterValidEnLastName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid En Last Name"),
        "registerPleaseEnterValidPassword":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid password"),
        "registerPleaseEnterValidTradeName":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid Trade name"),
        "registerPleaseEnterValidUaeWhatsAppNumber":
            MessageLookupByLibrary.simpleMessage(
                "Please enter a valid UAE WhatsApp Number"),
        "registerProfileImage":
            MessageLookupByLibrary.simpleMessage("Profile Image"),
        "registrationCommercialSubscriber":
            MessageLookupByLibrary.simpleMessage("Commercial Subscriber"),
        "registrationMember":
            MessageLookupByLibrary.simpleMessage("Follower Registration"),
        "registrationPersonalSubscriber":
            MessageLookupByLibrary.simpleMessage("Personal Subscriber"),
        "registrationRequired":
            MessageLookupByLibrary.simpleMessage("Registration is required"),
        "remove": MessageLookupByLibrary.simpleMessage("Remove"),
        "rent": MessageLookupByLibrary.simpleMessage("Rent"),
        "rentType": MessageLookupByLibrary.simpleMessage("Rent Type"),
        "rentTypeDaily": MessageLookupByLibrary.simpleMessage("Daily"),
        "rentTypeMonthly": MessageLookupByLibrary.simpleMessage("Monthly"),
        "rentTypePriceLabel": m25,
        "rentTypePriceNumberHint": m26,
        "rentTypeWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
        "rentTypeYearly": MessageLookupByLibrary.simpleMessage("Yearly"),
        "report": MessageLookupByLibrary.simpleMessage("Report"),
        "reports": MessageLookupByLibrary.simpleMessage("Reports"),
        "resetLabel": MessageLookupByLibrary.simpleMessage("Reset"),
        "results": MessageLookupByLibrary.simpleMessage("Results"),
        "retry": MessageLookupByLibrary.simpleMessage("Retry"),
        "saleDuc": MessageLookupByLibrary.simpleMessage("Sale DUC"),
        "save": MessageLookupByLibrary.simpleMessage("Save"),
        "saved": MessageLookupByLibrary.simpleMessage("Saved"),
        "scanMe": MessageLookupByLibrary.simpleMessage("Scan Me"),
        "scanThisCodeToStartWhatsappChat": MessageLookupByLibrary.simpleMessage(
            "Scan this code to start a WhatsApp chat with Damarota"),
        "search": MessageLookupByLibrary.simpleMessage("Search"),
        "searchCarMake":
            MessageLookupByLibrary.simpleMessage("Search Car Make"),
        "searchCars": MessageLookupByLibrary.simpleMessage("Search Cars"),
        "searchForUser":
            MessageLookupByLibrary.simpleMessage("Search for a user..."),
        "searchHint":
            MessageLookupByLibrary.simpleMessage("e.g. Toyota Camry 2025"),
        "searchKey": MessageLookupByLibrary.simpleMessage("Search Keyword"),
        "searchKeyOptional":
            MessageLookupByLibrary.simpleMessage("Search Keyword (optional)"),
        "searchKeyRequired": MessageLookupByLibrary.simpleMessage(
            "Please enter a search keyword"),
        "seats": MessageLookupByLibrary.simpleMessage("Seats"),
        "secondaryDamages":
            MessageLookupByLibrary.simpleMessage("Secondary Damages"),
        "seeAllFlashs": MessageLookupByLibrary.simpleMessage("See All Flashs"),
        "seeAllTrends": MessageLookupByLibrary.simpleMessage("See All Trends"),
        "seeAllTurbos": MessageLookupByLibrary.simpleMessage("See All Turbos"),
        "seeDetails": MessageLookupByLibrary.simpleMessage("See Details"),
        "select": MessageLookupByLibrary.simpleMessage("Select"),
        "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
        "selectAtLeastOneOption": MessageLookupByLibrary.simpleMessage(
            "Please select at least one option"),
        "selectCarMake":
            MessageLookupByLibrary.simpleMessage("Select Car Make"),
        "selectCarMakeFirst":
            MessageLookupByLibrary.simpleMessage("Select car make first"),
        "selectCarModel":
            MessageLookupByLibrary.simpleMessage("Select car model"),
        "selectCarModelFirst":
            MessageLookupByLibrary.simpleMessage("Select car model first"),
        "selectCarTrim":
            MessageLookupByLibrary.simpleMessage("Select car trim"),
        "selectFormType":
            MessageLookupByLibrary.simpleMessage("Select Form Type"),
        "selectImagesAndTitle": MessageLookupByLibrary.simpleMessage(
            "Please select images and add a title"),
        "selectMediaAndTitle": MessageLookupByLibrary.simpleMessage(
            "Please select an image or video and title"),
        "selectModelYear": MessageLookupByLibrary.simpleMessage("Select year"),
        "selectMotorWorld":
            MessageLookupByLibrary.simpleMessage("Select Motor World"),
        "selectOptions": MessageLookupByLibrary.simpleMessage("Select Options"),
        "selectOptionsLabel":
            MessageLookupByLibrary.simpleMessage("Select Options"),
        "selectPhotosLabel":
            MessageLookupByLibrary.simpleMessage("Select Photos"),
        "selectYearRangeHint": MessageLookupByLibrary.simpleMessage(
            "Select a model year range using either the slider or the fields below."),
        "selectedCountLabel": m27,
        "selectingCar1": MessageLookupByLibrary.simpleMessage(
            "Selecting Car 1 — use filters below"),
        "selectingCar2": MessageLookupByLibrary.simpleMessage(
            "Selecting Car 2 — use filters below"),
        "sell": MessageLookupByLibrary.simpleMessage("Sell"),
        "sellingCountry":
            MessageLookupByLibrary.simpleMessage("Selling Country"),
        "sellingCountryExportOnly":
            MessageLookupByLibrary.simpleMessage("Selling To Export only"),
        "sellingCountryLabel":
            MessageLookupByLibrary.simpleMessage("Selling Country"),
        "sellingCountryUAEAndExport":
            MessageLookupByLibrary.simpleMessage("UAE & Export Selling"),
        "sellingCountryUAEOnly":
            MessageLookupByLibrary.simpleMessage("Selling In UAE only"),
        "send": MessageLookupByLibrary.simpleMessage("Send"),
        "sendw": MessageLookupByLibrary.simpleMessage("Send WhatsApp"),
        "serverErrorTryAgain": MessageLookupByLibrary.simpleMessage(
            "Something went wrong. Please try again."),
        "servicesWithAdvancedMarketingTools":
            MessageLookupByLibrary.simpleMessage(
                "- Services with advanced marketing tools"),
        "settings": MessageLookupByLibrary.simpleMessage("Settings"),
        "share": MessageLookupByLibrary.simpleMessage("Share"),
        "shareWith": MessageLookupByLibrary.simpleMessage("Share with"),
        "shareWithAll": MessageLookupByLibrary.simpleMessage("Share with all"),
        "shareWithAllFollowers":
            MessageLookupByLibrary.simpleMessage("Share with all followers"),
        "shareWithAllFollowersAndSubscribers":
            MessageLookupByLibrary.simpleMessage(
                "Share with all followers and subscribers"),
        "shareWithAllFollowersAndSubscribersAndVisitors":
            MessageLookupByLibrary.simpleMessage(
                "Share with all followers and subscribers and visitors"),
        "shareWithAllSubscribers":
            MessageLookupByLibrary.simpleMessage("Share with all subscribers"),
        "shareWithAllVisitors":
            MessageLookupByLibrary.simpleMessage("Share with all visitors"),
        "shareWithClients":
            MessageLookupByLibrary.simpleMessage("Share with clients"),
        "shareWithColleagues":
            MessageLookupByLibrary.simpleMessage("Share with colleagues"),
        "shareWithCustomers":
            MessageLookupByLibrary.simpleMessage("Share with customers"),
        "shareWithFamily":
            MessageLookupByLibrary.simpleMessage("Share with family"),
        "shareWithFollowers":
            MessageLookupByLibrary.simpleMessage("Share with followers"),
        "shareWithFriends":
            MessageLookupByLibrary.simpleMessage("Share with friends"),
        "shareWithPartners":
            MessageLookupByLibrary.simpleMessage("Share with partners"),
        "shareWithSubscribers":
            MessageLookupByLibrary.simpleMessage("Share with subscribers"),
        "shareWithVisitors":
            MessageLookupByLibrary.simpleMessage("Share with visitors"),
        "showResults": MessageLookupByLibrary.simpleMessage("Show Results"),
        "showResultsWithCount": m28,
        "smartLaunchFree":
            MessageLookupByLibrary.simpleMessage("Smart Launch - Free"),
        "socialLinks": MessageLookupByLibrary.simpleMessage("Social Links"),
        "sold": MessageLookupByLibrary.simpleMessage("SOLD"),
        "soldAdds": MessageLookupByLibrary.simpleMessage("Sold Adds"),
        "soldTab": MessageLookupByLibrary.simpleMessage("Sold"),
        "soon": MessageLookupByLibrary.simpleMessage("Coming Soon"),
        "sortAlphabetically":
            MessageLookupByLibrary.simpleMessage("Sort Alphabetically"),
        "sortByFollowingStatus":
            MessageLookupByLibrary.simpleMessage("Sort by Following Status"),
        "sortLabel": MessageLookupByLibrary.simpleMessage("Sort"),
        "sortList": MessageLookupByLibrary.simpleMessage("Sort List"),
        "sortNewest": MessageLookupByLibrary.simpleMessage("Newest To Oldest"),
        "sortOldest": MessageLookupByLibrary.simpleMessage("Oldest To Newest"),
        "sortOptions": MessageLookupByLibrary.simpleMessage("Sort Options"),
        "speakYourFilterOrKeywords": MessageLookupByLibrary.simpleMessage(
            "Speak your filter or keywords to search."),
        "specMake": MessageLookupByLibrary.simpleMessage("Make"),
        "specModel": MessageLookupByLibrary.simpleMessage("Model"),
        "specPrice": MessageLookupByLibrary.simpleMessage("Price"),
        "specTrim": MessageLookupByLibrary.simpleMessage("Trim"),
        "specYear": MessageLookupByLibrary.simpleMessage("Year"),
        "specificationInformation":
            MessageLookupByLibrary.simpleMessage("Specification Information"),
        "specifications":
            MessageLookupByLibrary.simpleMessage("Specifications"),
        "specsTrim": MessageLookupByLibrary.simpleMessage("Specs Trim"),
        "speechInitFailed": MessageLookupByLibrary.simpleMessage(
            "Failed to initialize speech recognition"),
        "speechNotAvailable": MessageLookupByLibrary.simpleMessage(
            "Speech recognition not available on this device"),
        "speechTimeoutTryAgain": MessageLookupByLibrary.simpleMessage(
            "Speech timeout. Please try again."),
        "start": MessageLookupByLibrary.simpleMessage("Start"),
        "startConversation":
            MessageLookupByLibrary.simpleMessage("Start Conversation Now"),
        "startConversationNow":
            MessageLookupByLibrary.simpleMessage("Start the conversation now"),
        "startForFree":
            MessageLookupByLibrary.simpleMessage("- Start for free!"),
        "startYourJourneyWithARangeOfPackagesSuitableForIndividualsAndBusinesses":
            MessageLookupByLibrary.simpleMessage(
                "Start your journey with a range of packages suitable for individuals and businesses (owners, brokers, traders, companies, auctions, and showrooms) within a plan that meets your ambitions for display, marketing, and communication with effective and easy tools to reach your target customers."),
        "statistics": MessageLookupByLibrary.simpleMessage("Statistics"),
        "statisticsTab": MessageLookupByLibrary.simpleMessage("Statistics"),
        "statsAdds": MessageLookupByLibrary.simpleMessage("Adds"),
        "statsFlashs": MessageLookupByLibrary.simpleMessage("Flashs"),
        "statsGeneralStatistics":
            MessageLookupByLibrary.simpleMessage("General Statistics"),
        "statsPostsSection": MessageLookupByLibrary.simpleMessage("Posts"),
        "statsRating": MessageLookupByLibrary.simpleMessage("Rating"),
        "statsSolds": MessageLookupByLibrary.simpleMessage("Solds"),
        "statsStock": MessageLookupByLibrary.simpleMessage("Stock"),
        "statsSubscribers": MessageLookupByLibrary.simpleMessage("Subscribers"),
        "statsTrends": MessageLookupByLibrary.simpleMessage("Trends"),
        "statsTrendsAndFlashs":
            MessageLookupByLibrary.simpleMessage("Trends & Flashs"),
        "statsTurbos": MessageLookupByLibrary.simpleMessage("Turbos"),
        "statsTurbosSection": MessageLookupByLibrary.simpleMessage("Turbos"),
        "statsVisitors": MessageLookupByLibrary.simpleMessage("Visitors"),
        "steeringSide": MessageLookupByLibrary.simpleMessage("Steering Side"),
        "subCategoryNotFound":
            MessageLookupByLibrary.simpleMessage("Sub-category not found"),
        "subscriberProfile":
            MessageLookupByLibrary.simpleMessage("Subscriber Profile"),
        "subscribersWithCount": m29,
        "subscriptionBronze": MessageLookupByLibrary.simpleMessage("Bronze"),
        "subscriptionFree": MessageLookupByLibrary.simpleMessage("Free"),
        "subscriptionGold": MessageLookupByLibrary.simpleMessage("Gold"),
        "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
            "Your current subscription plan"),
        "subscriptionPlan":
            MessageLookupByLibrary.simpleMessage("Subscription Plan"),
        "subscriptionSilver": MessageLookupByLibrary.simpleMessage("Silver"),
        "subscriptionTier":
            MessageLookupByLibrary.simpleMessage("Subscription Plan"),
        "sunRoof": MessageLookupByLibrary.simpleMessage("Sun Roof"),
        "takeFromCamera":
            MessageLookupByLibrary.simpleMessage("Take from Camera"),
        "tapMicrophoneToStart": MessageLookupByLibrary.simpleMessage(
            "Tap the microphone to start talking..."),
        "technicalInformation":
            MessageLookupByLibrary.simpleMessage("Technical Information"),
        "thankYouForTrustingUs":
            MessageLookupByLibrary.simpleMessage("Thank you for trusting us!"),
        "thisCategoryWillBeAvailableSoon": MessageLookupByLibrary.simpleMessage(
            "This category will be available soon."),
        "thisPrivacyPolicyExplainsHowWeCollectUseDiscloseAndSafeguardYourInformationWhenYouAccessOrUseOurApplication":
            MessageLookupByLibrary.simpleMessage(
                "This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you access or use our application."),
        "threads": MessageLookupByLibrary.simpleMessage("Threads"),
        "tierBronze": MessageLookupByLibrary.simpleMessage("Bronze"),
        "tierFree": MessageLookupByLibrary.simpleMessage("Free"),
        "tierGold": MessageLookupByLibrary.simpleMessage("Gold"),
        "tierSilver": MessageLookupByLibrary.simpleMessage("Silver"),
        "tiktok": MessageLookupByLibrary.simpleMessage("TikTok"),
        "titleValidationError":
            MessageLookupByLibrary.simpleMessage("Please enter a valid Title"),
        "toLabel": MessageLookupByLibrary.simpleMessage("To"),
        "toYearMustBeBetween": m30,
        "totally": MessageLookupByLibrary.simpleMessage("Totally"),
        "transmission": MessageLookupByLibrary.simpleMessage("Transmission"),
        "trends": MessageLookupByLibrary.simpleMessage("Trends"),
        "trendsList": MessageLookupByLibrary.simpleMessage("Trends List"),
        "trustedSeller": MessageLookupByLibrary.simpleMessage("Trusted Seller"),
        "tryAgain": MessageLookupByLibrary.simpleMessage("Try Again"),
        "tryAgainLater":
            MessageLookupByLibrary.simpleMessage("Try again later"),
        "turbos": MessageLookupByLibrary.simpleMessage("Turbos"),
        "turbosList": MessageLookupByLibrary.simpleMessage("Turbos List"),
        "tweetAds": MessageLookupByLibrary.simpleMessage("Tweet Ads"),
        "typeMessage":
            MessageLookupByLibrary.simpleMessage("Type a message..."),
        "uae": MessageLookupByLibrary.simpleMessage("UAE"),
        "uaePrice": MessageLookupByLibrary.simpleMessage("UAE price"),
        "uaePriceNumber":
            MessageLookupByLibrary.simpleMessage("UAE price Number"),
        "uaePriceNumberHint":
            MessageLookupByLibrary.simpleMessage("UAE price Number"),
        "unFriend": MessageLookupByLibrary.simpleMessage("UnFriend"),
        "unRead": MessageLookupByLibrary.simpleMessage("UnRead"),
        "unableToDetectYearsInRange": MessageLookupByLibrary.simpleMessage(
            "Unable to detect years in this range."),
        "unableToMakeCall":
            MessageLookupByLibrary.simpleMessage("Unable to make the call"),
        "unfollow": MessageLookupByLibrary.simpleMessage("Unfollow"),
        "unknownCarMake": MessageLookupByLibrary.simpleMessage("Unknown"),
        "unknownSender": MessageLookupByLibrary.simpleMessage("Unknown Sender"),
        "updatedSuccessfully":
            MessageLookupByLibrary.simpleMessage("Updated successfully"),
        "usd": MessageLookupByLibrary.simpleMessage("USD"),
        "useStandardForm": MessageLookupByLibrary.simpleMessage(
            "Use our standard form to create your listing"),
        "userIdNotAvailable":
            MessageLookupByLibrary.simpleMessage("User ID is not available"),
        "vehicleTitle3Wheels": MessageLookupByLibrary.simpleMessage("3 Wheels"),
        "vehicleTitleAmbulance":
            MessageLookupByLibrary.simpleMessage("Ambulance"),
        "vehicleTitleAtv": MessageLookupByLibrary.simpleMessage("ATV"),
        "vehicleTitleBus": MessageLookupByLibrary.simpleMessage("Bus"),
        "vehicleTitleCaravan": MessageLookupByLibrary.simpleMessage("Caravan"),
        "vehicleTitleClassicCars":
            MessageLookupByLibrary.simpleMessage("Classic Cars"),
        "vehicleTitleConvertible":
            MessageLookupByLibrary.simpleMessage("Convertible"),
        "vehicleTitleCoupe": MessageLookupByLibrary.simpleMessage("Coupe"),
        "vehicleTitleCuv": MessageLookupByLibrary.simpleMessage("CUV"),
        "vehicleTitleEquipment":
            MessageLookupByLibrary.simpleMessage("Equipment"),
        "vehicleTitleGolfCart":
            MessageLookupByLibrary.simpleMessage("Golf Cart"),
        "vehicleTitleGrandTourer":
            MessageLookupByLibrary.simpleMessage("Grand Tourer"),
        "vehicleTitleHatch": MessageLookupByLibrary.simpleMessage("Hatch"),
        "vehicleTitleJetWater":
            MessageLookupByLibrary.simpleMessage("Jet Water"),
        "vehicleTitleLimousine":
            MessageLookupByLibrary.simpleMessage("Limousine"),
        "vehicleTitleMicro": MessageLookupByLibrary.simpleMessage("Micro"),
        "vehicleTitleMinibus": MessageLookupByLibrary.simpleMessage("Minibus"),
        "vehicleTitleMinivan": MessageLookupByLibrary.simpleMessage("Minivan"),
        "vehicleTitleModifiedCars":
            MessageLookupByLibrary.simpleMessage("Modified Cars"),
        "vehicleTitleMpv": MessageLookupByLibrary.simpleMessage("MPV"),
        "vehicleTitlePick": MessageLookupByLibrary.simpleMessage("Pick"),
        "vehicleTitleSedan": MessageLookupByLibrary.simpleMessage("Sedan"),
        "vehicleTitleSightSeeing":
            MessageLookupByLibrary.simpleMessage("Sight Seeing"),
        "vehicleTitleSpecialPurpose":
            MessageLookupByLibrary.simpleMessage("Special Purpose"),
        "vehicleTitleStation": MessageLookupByLibrary.simpleMessage("Station"),
        "vehicleTitleSuperSport":
            MessageLookupByLibrary.simpleMessage("Super Sport"),
        "vehicleTitleSuv": MessageLookupByLibrary.simpleMessage("SUV"),
        "vehicleTitleTrailer": MessageLookupByLibrary.simpleMessage("Trailer"),
        "vehicleTitleTruck": MessageLookupByLibrary.simpleMessage("Truck"),
        "vehicleTitleUtv": MessageLookupByLibrary.simpleMessage("UTV"),
        "vehicleTitleVan": MessageLookupByLibrary.simpleMessage("Van"),
        "verifiedBadge": MessageLookupByLibrary.simpleMessage("Verified"),
        "videoDurationHint": MessageLookupByLibrary.simpleMessage(
            "Recommended video length is 30 seconds, but you can upload a longer video if needed."),
        "videoTooLargeError": MessageLookupByLibrary.simpleMessage(
            "Video is too large. Please select a video smaller than 50MB"),
        "view": MessageLookupByLibrary.simpleMessage("View"),
        "views": MessageLookupByLibrary.simpleMessage("Views"),
        "visitOurSocialMediaSites": MessageLookupByLibrary.simpleMessage(
            "Visit our social media sites:"),
        "voiceFeaturePending": MessageLookupByLibrary.simpleMessage(
            "Voice messages need backend endpoint"),
        "voiceLabel": MessageLookupByLibrary.simpleMessage("Voice"),
        "voiceMessage": MessageLookupByLibrary.simpleMessage("Voice message"),
        "voiceSearch": MessageLookupByLibrary.simpleMessage("Voice Search"),
        "warranty": MessageLookupByLibrary.simpleMessage("Warranty"),
        "warrantyCertified":
            MessageLookupByLibrary.simpleMessage("Certified Warranty"),
        "warrantyLabel": MessageLookupByLibrary.simpleMessage("Warranty"),
        "warrantySellerUntilDelivery": MessageLookupByLibrary.simpleMessage(
            "Seller Warranty Until Delivery"),
        "warrantySellerUntilRegistration": MessageLookupByLibrary.simpleMessage(
            "Seller Warranty Until Registration"),
        "warrantyUAEAgent":
            MessageLookupByLibrary.simpleMessage("UAE Agent Warranty"),
        "weAimToBuildADigitalCommunityAmongVisitorsFollowersAndSubscribers":
            MessageLookupByLibrary.simpleMessage(
                "We aim to build a unique digital community among visitors, followers, and subscribers."),
        "weDoNotSellOrShareYourPersonalInformationWithThirdPartiesWithoutYourConsent":
            MessageLookupByLibrary.simpleMessage(
                "We do not sell or share your personal information with third parties without your consent, except where required by law."),
        "weOnlyCollectDataThatIsNecessaryForTheOperationOfOurServices":
            MessageLookupByLibrary.simpleMessage(
                "We only collect data that is necessary for the operation of our services, such as basic account information, usage statistics, and preferences."),
        "weStriveToBeTheLeaderInCredibleDigitalMarketingAndAdvertising":
            MessageLookupByLibrary.simpleMessage(
                "We strive to be the leader in credible digital marketing and advertising, driving sustainable sales growth for our clients through innovative and exceptional ad content that engages the target audience and builds our real community (Damarota)."),
        "weeklyPriceLabel":
            MessageLookupByLibrary.simpleMessage("Weekly Price"),
        "welcomeBack": MessageLookupByLibrary.simpleMessage("Welcome Back"),
        "wereExcitedToHaveYouBack": MessageLookupByLibrary.simpleMessage(
            "We\'re excited to have you back."),
        "whatsApp": MessageLookupByLibrary.simpleMessage("WhatsApp"),
        "whatsAppBusinessAccount":
            MessageLookupByLibrary.simpleMessage("WhatsApp Business Account"),
        "whatsAppNumber":
            MessageLookupByLibrary.simpleMessage("WhatsApp Number"),
        "whatsapp": MessageLookupByLibrary.simpleMessage("Whatsapp"),
        "world": MessageLookupByLibrary.simpleMessage("World"),
        "writeSomethingAboutYourself": MessageLookupByLibrary.simpleMessage(
            "Write something about yourself..."),
        "yearlyPriceLabel":
            MessageLookupByLibrary.simpleMessage("Yearly Price"),
        "yes": MessageLookupByLibrary.simpleMessage("Yes"),
        "youAreNowFollowing": m31,
        "youAreNowFollowingUser": m32,
        "youCanAlsoVisitOurWebsite": MessageLookupByLibrary.simpleMessage(
            "You can also visit our website"),
        "youHaveUnfollowed": m33,
        "youHaveUnfollowedUser": m34,
        "youMustHaveAtLeast2Images": MessageLookupByLibrary.simpleMessage(
            "You must have at least 2 images (including the main image)"),
        "youMustHaveAtLeast3Images": MessageLookupByLibrary.simpleMessage(
            "You must have at least 3 images"),
        "yourAdds": MessageLookupByLibrary.simpleMessage("Your Adds"),
        "yourCommunity": MessageLookupByLibrary.simpleMessage("Your Community"),
        "yourOneStopSocialPlatformForTheRealMotorWorld":
            MessageLookupByLibrary.simpleMessage(
                "Your one-stop social platform for the real Motor world, from trade to investment!"),
        "yourPosts": MessageLookupByLibrary.simpleMessage("Your Posts"),
        "yourPrivacyIsImportantToUs": MessageLookupByLibrary.simpleMessage(
            "Your privacy is important to us. We are committed to protecting your personal information and ensuring a safe experience when using our services."),
        "yourReelsStoryBeep":
            MessageLookupByLibrary.simpleMessage("Your Reels, Story, Beep"),
        "zero": MessageLookupByLibrary.simpleMessage("Zero"),
        "zeroCommissionDirectSale": MessageLookupByLibrary.simpleMessage(
            "- Zero % commission, direct sale"),
        "zeroTyping": MessageLookupByLibrary.simpleMessage("Zero / Typing"),
        "zoneCommercial":
            MessageLookupByLibrary.simpleMessage("Commercial Vehicles Zone"),
        "zoneHeavy":
            MessageLookupByLibrary.simpleMessage("Heavy Vehicles Zone"),
        "zoneHighPerformance":
            MessageLookupByLibrary.simpleMessage("High Performance Cars Zone"),
        "zoneLightMediumMotors":
            MessageLookupByLibrary.simpleMessage("Light and Medium Motors"),
        "zoneLightMediumVehicles": MessageLookupByLibrary.simpleMessage(
            "Light & Medium Vehicles Zone"),
        "zoneModified":
            MessageLookupByLibrary.simpleMessage("Modified Vehicles Zone"),
        "zoneOld": MessageLookupByLibrary.simpleMessage("Old Vehicles Zone"),
        "zonePowersports":
            MessageLookupByLibrary.simpleMessage("Powersports Vehicles Zone"),
        "zoneRecreation":
            MessageLookupByLibrary.simpleMessage("Recreation Vehicles Zone"),
        "zoneSpecial":
            MessageLookupByLibrary.simpleMessage("Special Vehicles Zone")
      };
}
