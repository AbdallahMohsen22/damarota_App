class UserModel {
  Result? result;

  UserModel({this.result});

  UserModel.fromJson(Map<String, dynamic> json) {
    result =
    json['result'] != null ? Result.fromJson(json['result']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (result != null) {
      data['result'] = result!.toJson();
    }
    return data;
  }
}

class Result {
  String? id;
  String? message;
  bool? isAuthenticated;
  String? username;
  String? email;
  List<String>? roles;
  String? token;
  String? expiresOn;
  String? refreshTokenExpiration;
  bool? emailConfirmed;

  Result(
      {this.id,
        this.message,
        this.isAuthenticated,
        this.username,
        this.email,
        this.roles,
        this.token,
        this.expiresOn,
        this.refreshTokenExpiration,
      this.emailConfirmed});


  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    message = json['message'];
    isAuthenticated = json['isAuthenticated'];
    username = json['username'];
    email = json['email'];
    roles = json['roles'].cast<String>();
    token = json['token'];
    expiresOn = json['expiresOn'];
    refreshTokenExpiration = json['refreshTokenExpiration'];
    emailConfirmed = json['emailConfirmed'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['message'] = message;
    data['isAuthenticated'] = isAuthenticated;
    data['username'] = username;
    data['email'] = email;
    data['roles'] = roles;
    data['token'] = token;
    data['expiresOn'] = expiresOn;
    data['refreshTokenExpiration'] = refreshTokenExpiration;
    data['emailConfirmed'] = emailConfirmed;
    return data;
  }
}
