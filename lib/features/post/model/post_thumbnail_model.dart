class PostThumbnailModel {
  final int postId;
  final int totalThumbnails;
  final List<String> thumbnails;

  PostThumbnailModel({
    required this.postId,
    required this.totalThumbnails,
    required this.thumbnails,
  });

  factory PostThumbnailModel.fromJson(Map<String, dynamic> json) {
    return PostThumbnailModel(
      postId: json['postId'] as int,
      totalThumbnails: json['totalThumbnails'] as int,
      thumbnails: (json['thumbnails'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
    );
  }
}
