class FollowedUser {
  final String id;
  final String firstName;
  final String? lastName;
  final String? imageLogo;
  final bool isBeeped;

  FollowedUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.imageLogo,
    required this.isBeeped,
  });

  factory FollowedUser.fromJson(Map<String, dynamic> json) {
    return FollowedUser(
      id: json['Id']?.toString() ?? '',
      firstName: json['FirstName']?.toString() ?? '',
      lastName: json['LastName']?.toString(),
      imageLogo: json['ImageLogo']?.toString(),
      isBeeped: _parseBeepedStatus(json['IsBeeped']),
    );
  }

  static bool _parseBeepedStatus(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }
}
