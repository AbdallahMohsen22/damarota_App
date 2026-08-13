class MyConnectionUser {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? firstNameArabic;
  final String? lastNameArabic;
  final String? userName;
  final String? imageLogo;
  final String? usersType;
  final bool? isVerifiedSeller;
  final bool? follows;
  final bool? isVerified;

  MyConnectionUser({
    this.id,
    this.firstName,
    this.lastName,
    this.firstNameArabic,
    this.lastNameArabic,
    this.userName,
    this.imageLogo,
    this.usersType,
    this.isVerifiedSeller,
    this.follows,
    this.isVerified,
  });

  factory MyConnectionUser.fromJson(Map<String, dynamic> json) {
    return MyConnectionUser(
      id: json['id']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      firstNameArabic: json['firstNameArabic']?.toString(),
      lastNameArabic: json['lastNameArabic']?.toString(),
      userName: json['userName']?.toString(),
      imageLogo: json['imageLogo']?.toString(),
      usersType: json['usersType']?.toString(),
      isVerifiedSeller: json['isVerifiedSeller'] as bool?,
      follows: json['follows'] as bool?,
      isVerified: json['isVerified'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'firstNameArabic': firstNameArabic,
    'lastNameArabic': lastNameArabic,
    'userName': userName,
    'imageLogo': imageLogo,
    'usersType': usersType,
    'isVerifiedSeller': isVerifiedSeller,
    'follows': follows,
    'isVerified': isVerified,
  };
}
