abstract class GithubFavoritesState {}

class FavoritesLoading extends GithubFavoritesState {}

class FavoritesLoaded extends GithubFavoritesState {
  final List<String> favoriteUsernames;
  FavoritesLoaded(this.favoriteUsernames);
  @override
  List<Object> get props => [favoriteUsernames];
}

class FavoritesError extends GithubFavoritesState {
  final String message;
  FavoritesError(this.message);
}