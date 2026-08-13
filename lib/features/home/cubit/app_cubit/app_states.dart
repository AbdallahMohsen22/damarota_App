abstract class AppStates {}

class InitialState extends AppStates {}

class ChangeBottomNavBarState extends AppStates {}


class ChangeBottomBarVisibilityState extends AppStates {}
/////////////
class NotificationCountUpdatedState extends AppStates {}
///////////////
class AppCheckUserState extends AppStates {
  final String? uId;
  final String? roles;
  final String? userToken;
  final String? userName;
  final String? profileType ;
  final String? useremail ;
  final bool? isAuth;
  final bool? isSignIn;
  final bool? emailConfirmed;

  AppCheckUserState({
    this.uId,
    this.roles,
    this.userToken,
    this.userName,
    this.profileType,this.isAuth,
    this.isSignIn,
    this.emailConfirmed,
    this.useremail
  });
}

class UpdateUserState extends AppStates {
  final String? uId;
  final String? roles;
  final String? userToken;
  final String? userName;
  final String? profileType;
  final bool? isAuth;
  final bool? isSignIn;
  final bool? emailConfirmed;
  final String? useremail ;


  UpdateUserState({
    this.uId,
    this.roles,
    this.userToken,
    this.userName,
    this.profileType,
    this.isAuth,
    this.isSignIn,
    this.emailConfirmed,
    this.useremail
  });
}
//
// class MotorZoneGetAllPostsLoadingState extends AppStates {}
// class MotorZoneGetAllPostsSuccessState extends AppStates {}
// class MotorZoneGetAllPostsErrorState extends AppStates {
//   final String errorMessage;
//
//   MotorZoneGetAllPostsErrorState({required this.errorMessage});
// }
