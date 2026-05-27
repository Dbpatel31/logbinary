import '../../../data/model/github_user_model.dart';
import '../../../data/model/github_repo_model.dart';

abstract class GithubUserDetailState {}

class UserDetailLoading extends GithubUserDetailState {}

class UserDetailSuccess extends GithubUserDetailState {
  final GithubUser userProfile;
  final List<GithubRepoModel> repositories;
  final String currentSort;

  UserDetailSuccess({
    required this.userProfile,
    required this.repositories,
    required this.currentSort,
  });
}

class UserDetailError extends GithubUserDetailState {
  final String message;
  UserDetailError(this.message);
}