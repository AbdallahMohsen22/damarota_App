import 'package:damarota_new/features/post/model/post_model.dart';

class MotorZonePostModel {
  MotorZonePostModel({
    this.posts,
  });

  MotorZonePostModel.fromJson(dynamic json) {
    if (json['posts'] != null) {
      posts = [];
      json['posts'].forEach((v) {
        posts?.add(Post.fromJson(v));
      });
    }
  }
  List<Post>? posts;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (posts != null) {
      map['posts'] = posts?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}
