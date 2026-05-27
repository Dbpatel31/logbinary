import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/details/github_user_detail_bloc.dart';

import '../bloc/details/github_user_detail_event.dart';
import '../bloc/details/github_user_detail_state.dart';
import '../bloc/favorites/github_favorites_bloc.dart';
import '../bloc/favorites/github_favorites_event.dart';
import '../bloc/favorites/github_favorites_state.dart';

class UserDetailScreen extends StatefulWidget {
  final String username;
  const UserDetailScreen({super.key, required this.username});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<GithubUserDetailBloc>().add(LoadUserProfile(widget.username));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.username),
        actions: [
          BlocBuilder<GithubFavoritesBloc, GithubFavoritesState>(
            builder: (context, favState) {
              bool isFav = false;
              if (favState is FavoritesLoaded) {
                isFav = favState.favoriteUsernames.contains(widget.username);
              }
              return IconButton(
                icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border, color: isFav ? Colors.amber : null),
                onPressed: () {
                  context.read<GithubFavoritesBloc>().add(ToggleFavoriteUser(widget.username));
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<GithubUserDetailBloc, GithubUserDetailState>(
        builder: (context, state) {
          if (state is UserDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is UserDetailSuccess) {
            final profile = state.userProfile;
            return Column(
              children: [
                // User Profile Header Info
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 40, backgroundImage: NetworkImage(profile.avatarUrl)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.name ?? profile.login, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  if (profile.bio != null) Text(profile.bio!, style: const TextStyle(color: Colors.grey)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem("Followers", profile.followers?.toString() ?? "0"),
                            _buildStatItem("Following", profile.following?.toString() ?? "0"),
                            _buildStatItem("Repos", profile.publicRepos?.toString() ?? "0"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Sorting Filter Layout
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Row(
                    children: [
                      const Text('Sort by: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      _buildSortChip(context, 'Stars', state.currentSort),
                      const SizedBox(width: 6),
                      _buildSortChip(context, 'Forks', state.currentSort),
                      const SizedBox(width: 6),
                      _buildSortChip(context, 'Updated', state.currentSort),
                    ],
                  ),
                ),

                // Repositories List
                Expanded(
                  child: ListView.builder(
                    itemCount: state.repositories.length,
                    itemBuilder: (context, index) {
                      final repo = state.repositories[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(repo.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (repo.description != null) Text(repo.description!, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.star_border, size: 16, color: Colors.amber),
                                  Text(' ${repo.stargazersCount} '),
                                  const Icon(Icons.device_hub, size: 16, color: Colors.grey),
                                  Text(' ${repo.forksCount} '),
                                  if (repo.language != null) Card(
                                    color: Colors.blueGrey.shade50,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      child: Text(repo.language!, style: const TextStyle(fontSize: 12)),
                                    ),
                                  )
                                ],
                              )
                            ],
                          ),
                          onTap: () => context.push('/user/${widget.username}/repo/${repo.name}'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          } else if (state is UserDetailError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String count) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  Widget _buildSortChip(BuildContext context, String criteria, String activeSort) {
    final isSelected = criteria == activeSort;
    return ChoiceChip(
      label: Text(criteria),
      selected: isSelected,
      onSelected: (_) {
        context.read<GithubUserDetailBloc>().add(ChangeRepoSort(criteria));
      },
    );
  }
}