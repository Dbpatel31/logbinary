import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logbinarytask/presentations/bloc/details/github_user_detail_bloc.dart';
import 'package:logbinarytask/presentations/bloc/favorites/github_favorites_bloc.dart';
import 'package:logbinarytask/presentations/bloc/favorites/github_favorites_event.dart';
import 'package:logbinarytask/presentations/bloc/search/github_search_bloc.dart';


import 'package:go_router/go_router.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'core/routing/app_router.dart';

import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GithubSearchBloc>(
          create: (context) => di.sl<GithubSearchBloc>(),
        ),
        BlocProvider<GithubUserDetailBloc>(
          create: (context) => di.sl<GithubUserDetailBloc>(),
        ),
        BlocProvider<GithubFavoritesBloc>(
          create: (context) => di.sl<GithubFavoritesBloc>()..add(LoadFavorites()),
        ),
      ],

      child: MaterialApp.router(
        title: 'GitHub Finder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,


        routerConfig: appRouter,
      ),
    );
  }
}