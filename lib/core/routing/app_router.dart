// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../presentations/screen/favorites_screen.dart';
// import '../../presentations/screen/repo_detail_screen.dart';
// import '../../presentations/screen/search_screen.dart';
// import '../../presentations/screen/user_detail_screen.dart';
//
//
// final GoRouter appRouter = GoRouter(
//   initialLocation: '/search',
//   routes: [
//     GoRoute(
//       path: '/search',
//       builder: (context, state) => const SearchScreen(),
//     ),
//     GoRoute(
//       path: '/user/:username',
//       builder: (context, state) {
//         final username = state.pathParameters['username']!;
//         return UserDetailScreen(username: username);
//       },
//     ),
//     GoRoute(
//       path: '/user/:username/repo/:reponame',
//       builder: (context, state) {
//         final username = state.pathParameters['username']!;
//         final reponame = state.pathParameters['reponame']!;
//         return RepoDetailScreen(username: username, repoName: reponame);
//       },
//     ),
//     GoRoute(
//       path: '/favorites',
//       builder: (context, state) => const FavoritesScreen(),
//     ),
//   ],
// );


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // 💡 આ ઇમ્પોર્ટ ઉમેરજો
import 'package:go_router/go_router.dart';

import '../../presentations/bloc/favorites/github_favorites_bloc.dart';
import '../../presentations/bloc/favorites/github_favorites_event.dart';
import '../../presentations/bloc/search/github_search_bloc.dart';
import '../../presentations/bloc/details/github_user_detail_bloc.dart';
import '../../injection_container.dart' as di; // 💡 આ ઇમ્પોર્ટ ઉમેરજો

import '../../presentations/screen/favorites_screen.dart';
import '../../presentations/screen/repo_detail_screen.dart';
import '../../presentations/screen/search_screen.dart';
import '../../presentations/screen/user_detail_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/search',
  routes: [
    // 🚀 અહીંથી મેજિક શરૂ થાય છે: ShellRoute આખી એપના સ્ટેટને પકડી રાખશે
    ShellRoute(
      builder: (context, state, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<GithubSearchBloc>.value(value: di.sl<GithubSearchBloc>()),
            BlocProvider<GithubUserDetailBloc>.value(value: di.sl<GithubUserDetailBloc>()),
            BlocProvider<GithubFavoritesBloc>.value(
              value: di.sl<GithubFavoritesBloc>()..add(LoadFavorites()), // 💡 એપ ખુલતા જ લોડ થશે
            ),
          ],
          child: child, // આ child એટલે તમે જે સ્ક્રીન પર હશો તે સ્ક્રીન
        );
      },
      routes: [
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: '/user/:username',
          builder: (context, state) {
            final username = state.pathParameters['username']!;
            return UserDetailScreen(username: username);
          },
        ),
        GoRoute(
          path: '/user/:username/repo/:reponame',
          builder: (context, state) {
            final username = state.pathParameters['username']!;
            final reponame = state.pathParameters['reponame']!;
            return RepoDetailScreen(username: username, repoName: reponame);
          },
        ),
        GoRoute(
          path: '/favorites',
          builder: (context, state) => const FavoritesScreen(),
        ),
      ],
    ),
  ],
);