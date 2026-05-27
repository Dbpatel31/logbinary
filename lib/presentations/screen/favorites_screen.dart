import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/favorites/github_favorites_bloc.dart';
import '../bloc/favorites/github_favorites_event.dart';
import '../bloc/favorites/github_favorites_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Profiles')),
      body: BlocBuilder<GithubFavoritesBloc, GithubFavoritesState>(
        builder: (context, state) {
          if (state is FavoritesLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is FavoritesLoaded) {
            if (state.favoriteUsernames.isEmpty) {
              return const Center(child: Text('No saved favorite users found.'));
            }
            return ListView.builder(
              itemCount: state.favoriteUsernames.length,
              itemBuilder: (context, index) {
                final username = state.favoriteUsernames[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(username, style: const TextStyle(fontWeight: FontWeight.bold)),

                    // 💡 ફેવરિટ સ્ક્રીન પરથી ડાયરેક્ટ રીમુવ કરવા માટે આ બટન ઉમેરો:
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () {
                        // આના પર ક્લિક કરવાથી અહીંથી જ નીકળી જશે
                        context.read<GithubFavoritesBloc>().add(ToggleFavoriteUser(username));
                      },
                    ),
                    onTap: () => context.push('/user/$username'),
                  ),
                );
              },
            );
          } else if (state is FavoritesError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}