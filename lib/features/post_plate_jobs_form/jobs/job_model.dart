import 'package:damarota_new/features/post/model/post_model.dart';

/// One job post from Jobs/GetAllPosts result.
class JobPost {
  User? user;
  bool? isLikes;
  bool? isSave;
  bool? isFollowe;
  JobPostInfo? post;
  bool? isVerified;

  JobPost({
    this.user,
    this.isLikes,
    this.isSave,
    this.isFollowe,
    this.post,
    this.isVerified,
  });

  /// From API GetAllPosts result item (camelCase or PascalCase).
  factory JobPost.fromApiMap(Map<String, dynamic> json) {
    final userMap = json['user'] ?? json['User'];
    final postMap = json['post'] ?? json['Post'];
    return JobPost(
      user: userMap != null && userMap is Map<String, dynamic>
          ? User.fromJson(Map<String, dynamic>.from(userMap))
          : null,
      isLikes: json['isLikes'] ?? json['IsLikes'],
      isSave: json['isSave'] ?? json['IsSave'],
      isFollowe: json['isFollowe'] ?? json['IsFollowe'],
      post: postMap != null && postMap is Map<String, dynamic>
          ? JobPostInfo.fromApiMap(Map<String, dynamic>.from(postMap))
          : null,
      isVerified: json['isVerified'] == true || json['IsVerified'] == true,
    );
  }
}

/// Job post content from API.
class JobPostInfo {
  int? id;
  String? userId;
  String? jobTitle;
  String? description;
  num? salary;
  int? likeCount;
  int? saveCount;
  int? report;
  bool? sold;
  int? countToday;
  int? countCall;
  int? countWhatsApp;
  int? countShare;
  int? countView;
  int? countBeep;
  int? countFeature;
  bool? feature;
  bool? refresh;
  String? createdAt;

  JobPostInfo({
    this.id,
    this.userId,
    this.jobTitle,
    this.description,
    this.salary,
    this.likeCount,
    this.saveCount,
    this.report,
    this.sold,
    this.countToday,
    this.countCall,
    this.countWhatsApp,
    this.countShare,
    this.countView,
    this.countBeep,
    this.countFeature,
    this.feature,
    this.refresh,
    this.createdAt,
  });

  static dynamic _v(Map<String, dynamic> json, String key) {
    final k2 = key.isEmpty ? key : key[0].toUpperCase() + key.substring(1);
    return json[key] ?? json[k2];
  }

  static int _intVal(Map<String, dynamic> json, String key) {
    final x = _v(json, key);
    if (x == null) return 0;
    if (x is int) return x;
    return int.tryParse(x.toString()) ?? 0;
  }

  factory JobPostInfo.fromApiMap(Map<String, dynamic> json) {
    return JobPostInfo(
      id: _v(json, 'id') != null ? (_v(json, 'id') is int ? _v(json, 'id') as int : int.tryParse(_v(json, 'id').toString())) : null,
      userId: _v(json, 'userId')?.toString(),
      jobTitle: _v(json, 'jobTitle')?.toString(),
      description: _v(json, 'description')?.toString(),
      salary: _v(json, 'salary') is num ? _v(json, 'salary') as num : num.tryParse(_v(json, 'salary')?.toString() ?? ''),
      likeCount: _intVal(json, 'likeCount'),
      saveCount: _intVal(json, 'saveCount'),
      report: _intVal(json, 'report'),
      sold: _v(json, 'sold') == true,
      countToday: _intVal(json, 'countToday'),
      countCall: _intVal(json, 'countCall'),
      countWhatsApp: _intVal(json, 'countWhatsApp'),
      countShare: _intVal(json, 'countShare'),
      countView: _intVal(json, 'countView'),
      countBeep: _intVal(json, 'countBeep'),
      countFeature: _intVal(json, 'countFeature'),
      feature: _v(json, 'feature') == true,
      refresh: _v(json, 'refresh') == true,
      createdAt: _v(json, 'createdAt')?.toString(),
    );
  }
}
