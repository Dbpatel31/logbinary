abstract class GithubSearchEvent {}

class OnQueryChanged extends GithubSearchEvent {
  final String query;
  OnQueryChanged(this.query);
}