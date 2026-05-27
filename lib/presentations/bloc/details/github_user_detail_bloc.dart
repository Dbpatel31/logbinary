import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/model/github_user_model.dart';
import '../../../data/model/github_repo_model.dart';
import '../../../domain/repositories/github_repository.dart';
import 'github_user_detail_event.dart';
import 'github_user_detail_state.dart';

class GithubUserDetailBloc extends Bloc<GithubUserDetailEvent, GithubUserDetailState> {
  final GithubRepository githubRepository;


  List<GithubRepoModel> _cachedRepos = [];
  late GithubUser _cachedUser;

  GithubUserDetailBloc(this.githubRepository) : super(UserDetailLoading()) {

    on<LoadUserProfile>((event, emit) async {
      emit(UserDetailLoading());
      try {

        final results = await Future.wait([
          githubRepository.getUserProfile(event.username),
          githubRepository.getUserRepos(event.username),
        ]);

        _cachedUser = results[0] as GithubUser;
        _cachedRepos = results[1] as List<GithubRepoModel>;


        _sortRepos('Stars');

        emit(UserDetailSuccess(
          userProfile: _cachedUser,
          repositories: List.from(_cachedRepos),
          currentSort: 'Stars',
        ));
      } catch (e) {
        emit(UserDetailError("Failed to fetch details: ${e.toString()}"));
      }
    });

    on<ChangeRepoSort>((event, emit) {
      if (state is UserDetailSuccess) {
        _sortRepos(event.sortBy);
        emit(UserDetailSuccess(
          userProfile: _cachedUser,
          repositories: List.from(_cachedRepos),
          currentSort: event.sortBy,
        ));
      }
    });
  }


  void _sortRepos(String criteria) {
    if (criteria == 'Stars') {
      _cachedRepos.sort((a, b) => b.stargazersCount.compareTo(a.stargazersCount));
    } else if (criteria == 'Forks') {
      _cachedRepos.sort((a, b) => b.forksCount.compareTo(a.forksCount));
    } else if (criteria == 'Updated') {
      _cachedRepos.sort((a, b) => (b.updatedAt ?? DateTime.now()).compareTo(a.updatedAt ?? DateTime.now()));
    }
  }
}