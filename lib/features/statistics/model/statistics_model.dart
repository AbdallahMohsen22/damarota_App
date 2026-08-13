class Statistics {
  Users? users;
  Posts? posts;
  Story? story;
  Reels? reels;

  Statistics({this.users, this.posts, this.story, this.reels});

  Statistics.fromJson(Map<String, dynamic> json) {
    users = json['users'] != null ? Users.fromJson(json['users']) : null;
    posts = json['posts'] != null ? Posts.fromJson(json['posts']) : null;
    story = json['story'] != null ? Story.fromJson(json['story']) : null;
    reels = json['reels'] != null ? Reels.fromJson(json['reels']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (users != null) data['users'] = users!.toJson();
    if (posts != null) data['posts'] = posts!.toJson();
    if (story != null) data['story'] = story!.toJson();
    if (reels != null) data['reels'] = reels!.toJson();
    return data;
  }
}

class Users {
  int? countFollower;
  int? countSubscriber;
  int? countVisitor;
  int? countEvaluation;
  int? countFollowerOfFollowing;

  Users({
    this.countFollower,
    this.countSubscriber,
    this.countVisitor,
    this.countEvaluation,
    this.countFollowerOfFollowing,
  });

  Users.fromJson(Map<String, dynamic> json) {
    countFollower = json['countFollower'];
    countSubscriber = json['countSubscriber'];
    countVisitor = json['countVisitor'];
    countEvaluation = json['countEvaluation'];
    countFollowerOfFollowing = json['countFollowerOFFollowing'];
  }

  Map<String, dynamic> toJson() => {
    'countFollower': countFollower,
    'countSubscriber': countSubscriber,
    'countVisitor': countVisitor,
    'countEvaluation': countEvaluation,
    'countFollowerOFFollowing': countFollowerOfFollowing,
  };
}

class Posts {
  int? countPosts;
  int? countPostSold;
  int? countPostLike;
  int? countPostSave;
  int? countPostToday;
  int? countPostCall;
  int? countPostWhatsApp;
  int? countPostShare;
  int? countPostBeep;
  int? countPostReport;
  int? countPostView;
  int? availablePost;

  Posts({
    this.countPosts,
    this.countPostSold,
    this.countPostLike,
    this.countPostSave,
    this.countPostToday,
    this.countPostCall,
    this.countPostWhatsApp,
    this.countPostShare,
    this.countPostBeep,
    this.countPostReport,
    this.countPostView,
    this.availablePost,
  });

  Posts.fromJson(Map<String, dynamic> json) {
    countPosts = json['countPosts'];
    countPostSold = json['countPostSold'];
    countPostLike = json['countPostLike'];
    countPostSave = json['countPostSave'];
    countPostToday = json['countPostToday'];
    countPostCall = json['countPostCall'];
    countPostWhatsApp = json['countPostWhatsApp'];
    countPostShare = json['countPostShare'];
    countPostBeep = json['countPostBeep'];
    countPostReport = json['countPostReport'];
    countPostView = json['countPostView'];
    availablePost = json['availablePost'];
  }

  Map<String, dynamic> toJson() => {
    'countPosts': countPosts,
    'countPostSold': countPostSold,
    'countPostLike': countPostLike,
    'countPostSave': countPostSave,
    'countPostToday': countPostToday,
    'countPostCall': countPostCall,
    'countPostWhatsApp': countPostWhatsApp,
    'countPostShare': countPostShare,
    'countPostBeep': countPostBeep,
    'countPostReport': countPostReport,
    'countPostView': countPostView,
    'availablePost': availablePost,
  };
}

class Story {
  int? countStory;
  int? countViewStory;
  int? countLikeStory;
  int? countStoryBeep;
  int? countStoryCall;
  int? countStoryShare;
  int? countStoryWhatsApp;

  Story({
    this.countStory,
    this.countViewStory,
    this.countLikeStory,
    this.countStoryBeep,
    this.countStoryCall,
    this.countStoryShare,
    this.countStoryWhatsApp,
  });

  Story.fromJson(Map<String, dynamic> json) {
    countStory = json['countStory'];
    countViewStory = json['countViewStory'];
    countLikeStory = json['countLikeStory'];
    countStoryBeep = json['countStoryBeep'];
    countStoryCall = json['countStoryCall'];
    countStoryShare = json['countStoryShare'];
    countStoryWhatsApp = json['countStoryWhatsApp'];
  }

  Map<String, dynamic> toJson() => {
    'countStory': countStory,
    'countViewStory': countViewStory,
    'countLikeStory': countLikeStory,
    'countStoryBeep': countStoryBeep,
    'countStoryCall': countStoryCall,
    'countStoryShare': countStoryShare,
    'countStoryWhatsApp': countStoryWhatsApp,
  };
}

class Reels {
  int? countReels;
  int? countViewReels;
  int? countLikeReels;
  int? countBeepReels;
  int? countCallReels;
  int? countShareReels;
  int? countWhatsAppReels;

  Reels({
    this.countReels,
    this.countViewReels,
    this.countLikeReels,
    this.countBeepReels,
    this.countCallReels,
    this.countShareReels,
    this.countWhatsAppReels,
  });

  Reels.fromJson(Map<String, dynamic> json) {
    countReels = json['countReels'];
    countViewReels = json['countViewReels'];
    countLikeReels = json['countLikeReels'];
    countBeepReels = json['countBeepReels'];
    countCallReels = json['countCallReels'];
    countShareReels = json['countShareReels'];
    countWhatsAppReels = json['countWhatsAppReels'];
  }

  Map<String, dynamic> toJson() => {
    'countReels': countReels,
    'countViewReels': countViewReels,
    'countLikeReels': countLikeReels,
    'countBeepReels': countBeepReels,
    'countCallReels': countCallReels,
    'countShareReels': countShareReels,
    'countWhatsAppReels': countWhatsAppReels,
  };
}
