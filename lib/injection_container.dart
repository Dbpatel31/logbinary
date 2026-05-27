import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:logbinarytask/presentations/bloc/details/github_user_detail_bloc.dart';
import 'package:logbinarytask/presentations/bloc/favorites/github_favorites_bloc.dart';
import 'package:logbinarytask/presentations/bloc/search/github_search_bloc.dart';
import 'core/network/dio_client.dart'; // તમારો સાચો પાથ સેટ કરવો
import 'data/service/local_storage_service.dart';
import 'data/source/github_remote_data_source.dart';
import 'domain/repositories/github_repository.dart';
import 'domain/usecase/github_repository_impl.dart';


final sl = GetIt.instance;

Future<void> init() async {

  final storageService = await LocalStorageService.init();
  sl.registerLazySingleton<LocalStorageService>(() => storageService);


  sl.registerLazySingleton<Dio>(() => Dio());


  sl.registerLazySingleton(() => DioClient(sl<Dio>(), sl<LocalStorageService>()));

  // 2. Data Sources
  sl.registerLazySingleton<GithubRemoteDataSource>(
        () => GithubRemoteDataSourceImpl(sl()),
  );

  // 3. Repositories
  sl.registerLazySingleton<GithubRepository>(
        () => GithubRepositoryImpl(sl()),
  );


  sl.registerFactory(() => GithubSearchBloc(sl()));
  sl.registerFactory(() => GithubUserDetailBloc(sl()));
  sl.registerFactory(() => GithubFavoritesBloc(sl()));
}