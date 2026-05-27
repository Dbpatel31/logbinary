import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/repositories/github_repository.dart';
import 'github_search_event.dart';
import 'github_search_state.dart';

class GithubSearchBloc extends Bloc<GithubSearchEvent, GithubSearchState> {
  final GithubRepository githubRepository;

  GithubSearchBloc(this.githubRepository) : super(SearchInitial()) {
    on<OnQueryChanged>(
          (event, emit) async {
        if (event.query.trim().isEmpty) {
          emit(SearchInitial());
          return;
        }

        emit(SearchLoading());
        try {
          final users = await githubRepository.searchUsers(event.query);
          if (users.isEmpty) {
            emit(SearchError("User not found"));
          } else {
            emit(SearchSuccess(users));
          }
        } catch (e) {
          print("🚨 Actual Search Error: $e");
          emit(SearchError("User not found gracefully."));
        }
      },

      transformer: (events, mapper) {
        return events
            .debounceTime(const Duration(milliseconds: 400))
            .flatMap(mapper);
      },
    );
  }
}