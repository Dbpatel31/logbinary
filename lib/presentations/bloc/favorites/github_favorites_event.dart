abstract class GithubFavoritesEvent {}

class LoadFavorites extends GithubFavoritesEvent {}

class ToggleFavoriteUser extends GithubFavoritesEvent {
  final String username;
  ToggleFavoriteUser(this.username);
}