/// DTO for creating a job post.
/// Matches API: POST Jobs/AddPost body.
class JobPostCreateDTO {
  final String? userId;
  final String? jobTitle;
  final String? description;
  final num? salary;

  JobPostCreateDTO({
    this.userId,
    this.jobTitle,
    this.description,
    this.salary,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'userId': userId ?? '',
      'jobTitle': jobTitle ?? '',
      'description': description ?? '',
      'salary': salary ?? 0,
    };
  }
}
