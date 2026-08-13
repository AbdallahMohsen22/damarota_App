part of 'sorrting_cubit.dart';

abstract class SortingStates {}

class SortingInitial extends SortingStates {}

class PostsLoading extends SortingStates {}

class PostsSuccess extends SortingStates {
  List<Post> postList;
  PostsSuccess({required this.postList});
}

class PostsFailed extends SortingStates {}

class NoFilterSelected extends SortingStates {}
