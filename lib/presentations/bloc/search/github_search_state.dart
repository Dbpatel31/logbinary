import '../../../data/model/github_user_model.dart';

abstract class GithubSearchState {}

class SearchInitial extends GithubSearchState {}
class SearchLoading extends GithubSearchState {}
class SearchSuccess extends GithubSearchState {
  final List<GithubUser> users;
  SearchSuccess(this.users);
}
class SearchError extends GithubSearchState {
  final String message;
  SearchError(this.message);
}