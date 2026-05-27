import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/service/local_storage_service.dart';
import 'github_favorites_event.dart';
import 'github_favorites_state.dart';

class GithubFavoritesBloc extends Bloc<GithubFavoritesEvent, GithubFavoritesState> {
  final LocalStorageService localStorageService;

  GithubFavoritesBloc(this.localStorageService) : super( FavoritesLoaded([])) {

    on<LoadFavorites>((event, emit) async {
      try {
        final favorites = await localStorageService.getFavoriteUsernames();
        emit(FavoritesLoaded(List.from(favorites)));
      } catch (e) {
        emit(FavoritesError("Error: ${e.toString()}"));
      }
    });

    on<ToggleFavoriteUser>((event, emit) async {
      try {
        await localStorageService.toggleFavorite(event.username);
        final updatedFavorites = await localStorageService.getFavoriteUsernames();
        emit(FavoritesLoaded(List.from(updatedFavorites)));
      } catch (e) {
        emit(FavoritesError("Failed to update favorite."));
      }
    });
  }
}