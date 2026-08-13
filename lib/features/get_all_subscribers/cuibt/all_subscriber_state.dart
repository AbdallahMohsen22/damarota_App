import 'package:equatable/equatable.dart';

import '../../myfollowing/model/my_connection_user.dart';
import '../model/community_model.dart';

abstract class SubscriberState extends Equatable {
  const SubscriberState();

  @override
  List<Object> get props => [];
}

class SubscriberInitial extends SubscriberState {}

class SubscriberLoading extends SubscriberState {}

class SubscriberLoaded extends SubscriberState {
  final List<Subscriber> subscribers;

  const SubscriberLoaded(this.subscribers);

  @override
  List<Object> get props => [subscribers];
}

class SubscriberError extends SubscriberState {
  final String error;

  const SubscriberError(this.error);

  @override
  List<Object> get props => [error];
}

class FollowerInitial extends SubscriberState {}

class FollowerLoading extends SubscriberState {}

class FollowerLoaded extends SubscriberState {
  final List<Follower> followers;

  const FollowerLoaded(this.followers);

  @override
  List<Object> get props => [followers];
}

class FollowerError extends SubscriberState {
  final String error;

  const FollowerError(this.error);

  @override
  List<Object> get props => [error];
}

class MyFollowerInitial extends SubscriberState {}

class MyFollowerLoading extends SubscriberState {}

class MyFollowerLoaded extends SubscriberState {
  final List<MyConnectionUser> followers;

  const MyFollowerLoaded(this.followers);

  @override
  List<Object> get props => [followers];
}

class MyFollowerError extends SubscriberState {
  final String error;

  const MyFollowerError(this.error);

  @override
  List<Object> get props => [error];
}

class MyFollowersAndFollowingLoaded extends SubscriberState {
  final List<MyConnectionUser> followers;
  final List<MyConnectionUser> following;

  const MyFollowersAndFollowingLoaded(this.followers, this.following);

  @override
  List<Object> get props => [followers, following];
}

class MyFollowingInitial extends SubscriberState {}

class MyFollowingLoading extends SubscriberState {}

class MyFollowingLoaded extends SubscriberState {
  final List<MyConnectionUser> following;

  const MyFollowingLoaded(this.following);

  @override
  List<Object> get props => [following];
}

class MyFollowingError extends SubscriberState {
  final String error;

  const MyFollowingError(this.error);

  @override
  List<Object> get props => [error];
}

//////////////////////////////////////////////////
class UnfollowSuccess extends SubscriberState {
  final String unfollowedUserId;

  const UnfollowSuccess(this.unfollowedUserId);

  @override
  List<Object> get props => [unfollowedUserId];
}

class UnfollowError extends SubscriberState {
  final String error;

  const UnfollowError(this.error);

  @override
  List<Object> get props => [error];
}
