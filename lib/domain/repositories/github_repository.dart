

import '../../data/model/github_repo_model.dart';
import '../../data/model/github_user_model.dart';

abstract class GithubRepository {
  Future<List<GithubUser>> searchUsers(String query);
  Future<GithubUser> getUserProfile(String username);
  Future<List<GithubRepoModel>> getUserRepos(String username);
  Future<Map<String, dynamic>> getRepoDetail(String owner, String repo);
  Future<String> getRepoReadme(String owner, String repo);
}