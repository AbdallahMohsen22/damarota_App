abstract class AboutState {}

class AboutInitial extends AboutState {}

class AboutLoading extends AboutState {}

class AboutUpdateSuccess extends AboutState {
  final String updatedAbout;
  AboutUpdateSuccess(this.updatedAbout);
}

class SocialLinksUpdateSuccess extends AboutState {}

class AboutError extends AboutState {
  final String message;
  AboutError(this.message);
}
