import 'package:damarota_new/features/main_category/model/category_model.dart';
import 'package:damarota_new/features/sub_categories/model/sub_categories_model.dart';
import 'package:equatable/equatable.dart';

abstract class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<Category> categories;
  final int countPosts;

  const CategoryLoaded(this.categories, this.countPosts);

  @override
  List<Object?> get props => [categories, countPosts];
}

class CategoryError extends CategoryState {
  final String error;

  const CategoryError(this.error);

  @override
  List<Object?> get props => [error];
}

class SubCategoryInitial extends CategoryState {}

class SubCategoryLoading extends CategoryState {}

class SubCategoryLoaded extends CategoryState {
  final List<Subcategory> subCategories;

  const SubCategoryLoaded(this.subCategories);

  @override
  List<Object?> get props => [subCategories];
}

class SubCategoryError extends CategoryState {
  final String error;

  const SubCategoryError(this.error);

  @override
  List<Object?> get props => [error];
}
