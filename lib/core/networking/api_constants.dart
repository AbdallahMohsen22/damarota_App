class ApiConstants {
  /// ${ApiConstants.apiBaseUrl}
  static const bool isLocal = false;
  //https://damarota012-001-site1.rtempurl.com/api/
  static const String apiBaseUrl = isLocal
      ? "http://192.168.70.169:5081/api/"
      // : "https://damarota012-001-site1.rtempurl.com/api/";
      : "https://damarotaportal-001-site1.gtempurl.com/api/";
  // : "http://moatazadel-001-site1.ktempurl.com/api/";
  static const String imageApi = false
      ? "http://192.168.70.169:5081/"
      // : "https://damarota012-001-site1.rtempurl.com/";
      : "https://damarotaportal-001-site1.gtempurl.com/";

  // : "http://moatazadel-001-site1.ktempurl.com/";
  static const String baseUrl = isLocal
      ? "http://192.168.70.169:5081/api"
      // : "https://damarota012-001-site1.rtempurl.com/api";
      : "https://damarotaportal-001-site1.gtempurl.com/api";

  // : "http://moatazadel-001-site1.ktempurl.com/api";
  static const String login = "Auth/Login";
  static const String registerFollower = "Auth/Register/Follower";
  static const String registerSubscriber = "Auth/Register/Subscriber";
  static const String updateSubscriberProfile = "Auth/UpdateSubProfile";
  static const String updateFollowerProfile = "Auth/UpdateFollowerProfile";
  // "Admin/Login/Admin";

  static const String getPosts = "Posts/GetPost";
  static const String getPostsSellNew = "SortAndFilter/PostsFilterShowNewSell";
  static const String getPostsSellDamage = "SortAndFilter/PostsFilterShow";
  static const String getPostsSellUsed = "SortAndFilter/PostsFilterShow";
  static const String getPostsAuctionNew =
      "SortAndFilter/PostsFilterShow?Cat1=auction&cat2=new";
  static const String getPostsAuctionDamage =
      "SortAndFilter/PostsFilterShow?Cat1=auction&cat2=damage";
  static const String getPostsAuctionUsed =
      "SortAndFilter/PostsFilterShow?Cat1=auction&cat2=used";
  static const String getPostsSwapNew =
      "SortAndFilter/PostsFilterShow?Cat1=swap&cat2=new";
  static const String getPostsSwapDamage =
      "SortAndFilter/PostsFilterShow?Cat1=swap&cat2=damage";
  static const String getPostsSwapUsed =
      "SortAndFilter/PostsFilterShow?Cat1=swap&cat2=used";
  static const String addPost = "Posts/AddPosts";
  static const String editPost = "Posts/UpdatePost";
  static const String getAllMyPosts = "Profile/Profile/GetAllMyPosts?id=";
  static const String getProfile = "Profile/GetUser";
  static const String tokenTitle = "Authorization";
  static const String tokenBody = "Basic MTExODQwODU6NjAtZGF5ZnJlZXRyaWFs";
  static const String contentTypeTitle = 'Content-Type';
  static const String contentTypeBody = 'multipart/form-data';
  static const String getAllCar = 'Car/GetAllCar';
  static const String addCar = 'Car/AddCar';
  static const String register = 'Account/User/Register';
  static const String confirmEmail = 'Email/Send Email/';
  static const String confirmOtp = 'Email/Send Confirmation Email/';
  static const String getVideoById = 'Stories/GetoneVideo/';
  static const String addReels = 'ReelsAndStories/AddReels';
  static const String addStories = 'ReelsAndStories/AddStory';
  static const String priceSortDesc = 'SortAndFilter/SortPostsPriceDescending';
  static const String priceSortAesc = 'SortAndFilter/SortPostsPriceAescending';
  static const String kiloSortDesc =
      'SortAndFilter/SortPostsKilometersDescending';
  static const String kiloSortAesc =
      'SortAndFilter/SortPostsKilometersAescending';
  static const String dateSortAesc =
      'SortAndFilter/SortPostsDateTimeAescending';
  static const String dateSortDesc =
      'SortAndFilter/SortPostsDateTimeDescending';
  static const String modelSortAesc =
      'SortAndFilter/SortPostsModelYearAescending';
  static const String modelSortDesc =
      'SortAndFilter/SortPostsModelYearDescending';
  // static const String getAllPosts = 'Posts/GetAllPosts';
  static const String getAllPosts = 'Posts/GetAllPostsWithLikeAndSave2';
  static const String featurePosts = 'Posts/AddFeatureOnPost/';
  static const String refreshPosts = 'Posts/AddRefreshOnPost/';
  static const String likePosts = 'Like/AddLikesOnPosts';
  static const String unLikePosts = 'Like/DeleteLike';
  static const String getOnePost = 'Posts/GetOnePost';
  static const String savePost = 'SavePosts/AddSaveOnPosts';
  static const String unSavePost = 'SavePosts/DeleteSave';
  static const String filterOnPosts = 'SortAndFilter/FilterOnPost';
  static const String filterSortOnPosts =
      'SortAndFilter/FilterInPostsUsingAllField';
  static const String getGeneralNotifications =
      'Notification/GetGeneralNotifications';
  static const String getUserNotifications =
      'Notification/GetUserNotifications';

  // Plate posts — link: api/PlatePosts/addPost
  static const String platePostsBase = 'PlatePosts';
  static const String platePostsAddPost = '$platePostsBase/addPost';
  static const String platePostsGetAllPosts = '$platePostsBase/GetAllPosts';
  static const String platePostsGetOnePost = '$platePostsBase/GetOnePost';
  static const String platePostsGetOnePostForUser =
      '$platePostsBase/GetOnePostForUser';
  static const String platePostsUpdatePost = '$platePostsBase/UpdatePost';
  static const String platePostsDeletePost = '$platePostsBase/DeletePost';
  static const String platePostsSoldPost = '$platePostsBase/AddPostOnSold';
  static const String platePostsReturnFromSold =
      '$platePostsBase/ReturnPostFromSold';
  static const String platePostsAddLike = '$platePostsBase/AddLike';
  static const String platePostsDeleteLike = '$platePostsBase/DeleteLike';
  static const String platePostsAddSave = '$platePostsBase/AddSave';
  static const String platePostsDeleteSave = '$platePostsBase/DeleteSave';
  static const String platePostsAddMention = '$platePostsBase/AddMention';
  static const String platePostsAddCall = '$platePostsBase/AddCall';
  static const String platePostsAddShare = '$platePostsBase/AddShare';
  static const String platePostsAddWhatsApp = '$platePostsBase/AddWhatsApp';
  static const String platePostsAddReport = '$platePostsBase/AddReport';

  // Jobs
  static const String jobsBase = 'Jobs';
  static const String jobsAddPost = '$jobsBase/AddPost';
  static const String jobsGetAllPosts = '$jobsBase/GetAllPosts';

  static const String getPostThumbnails = 'Posts/GetPostThumbnails/';
}

class ApiErrors {
  static const String badRequestError = "badRequestError";
  static const String noContent = "noContent";
  static const String forbiddenError = "forbiddenError";
  static const String unauthorizedError = "unauthorizedError";
  static const String notFoundError = "notFoundError";
  static const String conflictError = "conflictError";
  static const String internalServerError = "internalServerError";
  static const String unknownError = "unknownError";
  static const String timeoutError = "timeoutError";
  static const String defaultError = "defaultError";
  static const String cacheError = "cacheError";
  static const String noInternetError = "noInternetError";
  static const String loadingMessage = "loading_message";
  static const String retryAgainMessage = "retry_again_message";
  static const String ok = "Ok";
}
