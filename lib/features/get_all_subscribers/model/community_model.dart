class Subscriber {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? userName;
  final String? imageLogo;
  bool? follows;
  final bool? isVerifiedSeller;
  final String? subscriptionTier;
  final bool? emailConfirmed;
  final bool? isVerified;

  Subscriber({
    this.id,
    this.firstName,
    this.lastName,
    this.userName,
    this.imageLogo,
    this.follows,
    this.isVerifiedSeller,
    this.subscriptionTier,
    this.emailConfirmed,
    this.isVerified,
  });

  factory Subscriber.fromJson(Map<String, dynamic> json) {
    return Subscriber(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      userName: json['userName'],
      imageLogo: json['imageLogo'],
      follows: json['follows'],
      isVerifiedSeller: json['isVerifiedSeller'] as bool?,
      subscriptionTier: json['subscriptionTier']?.toString(),
      emailConfirmed: json['emailConfirmed'] as bool?,
      isVerified: json['isVerified'] as bool?,
    );
  }
}

class Follower {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? userName;
  final String? imageLogo;
  bool? follows;
  final bool? isVerifiedSeller;
  final String? subscriptionTier;
  final bool? emailConfirmed;
  final bool? isVerified;

  Follower({
    this.id,
    this.firstName,
    this.lastName,
    this.userName,
    this.imageLogo,
    this.follows,
    this.isVerifiedSeller,
    this.subscriptionTier,
    this.emailConfirmed,
    this.isVerified,
  });

  factory Follower.fromJson(Map<String, dynamic> json) {
    return Follower(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      userName: json['userName'],
      imageLogo: json['imageLogo'],
      follows: json['follows'],
      isVerifiedSeller: json['isVerifiedSeller'] as bool?,
      subscriptionTier: json['subscriptionTier']?.toString(),
      emailConfirmed: json['emailConfirmed'] as bool?,
      isVerified: json['isVerified'] as bool?,
    );
  }
}
