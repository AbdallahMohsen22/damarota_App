class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String imageLogo;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.imageLogo,
  });

  // Factory method to create a UserModel instance from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      imageLogo: json['imageLogo'],
    );
  }
}
