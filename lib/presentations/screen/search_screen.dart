import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/favorites/github_favorites_state.dart';
import '../bloc/search/github_search_bloc.dart';
import '../bloc/search/github_search_event.dart';
import '../bloc/search/github_search_state.dart';
import '../bloc/favorites/github_favorites_bloc.dart';
import '../bloc/favorites/github_favorites_event.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<GithubFavoritesBloc>().add(LoadFavorites());
    return Scaffold(
      appBar: AppBar(
        title: const Text('GitHub Profile Explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              context.read<GithubFavoritesBloc>().add(LoadFavorites());
              context.push('/favorites');
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Search GitHub Users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (query) {
                context.read<GithubSearchBloc>().add(OnQueryChanged(query));
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<GithubSearchBloc, GithubSearchState>(
                builder: (context, state) {
                  if (state is SearchInitial) {
                    return const Center(child: Text('Start typing to explore profiles...'));
                  } else if (state is SearchLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is SearchSuccess) {
                    return ListView.builder(
                      itemCount: state.users.length,
                      itemBuilder: (context, index) {
                        final user = state.users[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(backgroundImage: NetworkImage(user.avatarUrl)),
                            title: Text(user.login, style: const TextStyle(fontWeight: FontWeight.bold)),


                            trailing: BlocBuilder<GithubFavoritesBloc, GithubFavoritesState>(
                              builder: (context, favState) {
                                bool isFav = false;

                                if (favState is FavoritesLoaded) {

                                  isFav = favState.favoriteUsernames.contains(user.login);
                                }

                                return IconButton(
                                  icon: Icon(
                                    isFav ? Icons.favorite : Icons.favorite_border,
                                    color: isFav ? Colors.red : Colors.grey,
                                  ),
                                  onPressed: () {

                                    context.read<GithubFavoritesBloc>().add(ToggleFavoriteUser(user.login));
                                  },
                                );
                              },
                            ),
                            onTap: () => context.push('/user/${user.login}'),
                          ),
                        );
                      },
                    );
                  } else if (state is SearchError) {
                    return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}