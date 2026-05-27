import '../../data/model/github_repo_model.dart';
import '../../data/model/github_user_model.dart';
import '../../data/source/github_remote_data_source.dart';
import '../../domain/repositories/github_repository.dart';


class GithubRepositoryImpl implements GithubRepository {
  final GithubRemoteDataSource remoteDataSource;


  GithubRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<GithubUser>> searchUsers(String query) async {
    try {
      return await remoteDataSource.searchUsers(query);
    } catch (e) {
      throw Exception("Search Error: $e");
    }
  }

  @override
  Future<GithubUser> getUserProfile(String username) async {
    try {
      return await remoteDataSource.getUserProfile(username);
    } catch (e) {
      throw Exception("Profile Fetch Error: $e");
    }
  }

  @override
  Future<List<GithubRepoModel>> getUserRepos(String username) async {
    try {
      return await remoteDataSource.getUserRepos(username);
    } catch (e) {
      throw Exception("Repositories Fetch Error: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> getRepoDetail(String owner, String repo) async {
    try {
      return await remoteDataSource.getRepoDetail(owner, repo);
    } catch (e) {
      throw Exception("Repo Detail Fetch Error: $e");
    }
  }

  @override
  Future<String> getRepoReadme(String owner, String repo) async {
    try {
      return await remoteDataSource.getRepoReadme(owner, repo);
    } catch (e) {
      throw Exception("README Fetch Error: $e");
    }
  }
}