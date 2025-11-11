part of 'home_cubit.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeSuccess extends HomeState {
  final UserProfileModel user;
  final List<ChatThreadModel> threads;

  const HomeSuccess(this.user, this.threads);

  @override
  List<Object> get props => [user, threads];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);

  @override
  List<Object> get props => [message];
}

final class SearchInitial extends HomeState {}

final class SearchLoading extends HomeState {}

final class SearchSuccess extends HomeState {
  final List<UserProfileModel> results;

  const SearchSuccess(this.results);

  @override
  List<Object> get props => [results];
}

final class SearchError extends HomeState {
  final String message;

  const SearchError(this.message);

  @override
  List<Object> get props => [message];
}

final class ProfileEditLoading extends HomeState {}

final class ProfileEditSuccess extends HomeState {
  final String message;

  const ProfileEditSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class ProfileEditError extends HomeState {
  final String message;

  const ProfileEditError(this.message);

  @override
  List<Object> get props => [message];
}
