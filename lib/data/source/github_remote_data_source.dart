import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../model/github_repo_model.dart';
import '../model/github_user_model.dart';


abstract class GithubRemoteDataSource {
  Future<List<GithubUser>> searchUsers(String query);
  Future<GithubUser> getUserProfile(String username);
  Future<List<GithubRepoModel>> getUserRepos(String username);
  Future<Map<String, dynamic>> getRepoDetail(String owner, String repo);
  Future<String> getRepoReadme(String owner, String repo);
}

class GithubRemoteDataSourceImpl implements GithubRemoteDataSource {
  final DioClient _dioClient;

  GithubRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<GithubUser>> searchUsers(String query) async {
    try {
      final response = await _dioClient.dio.get('search/users', queryParameters: {'q': query});
      if (response.statusCode == 200) {
        final items = response.data['items'] as List;
        return items.map((json) => GithubUser.fromJson(json)).toList();
      } else {
        throw Exception("Failed to search users");
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<GithubUser> getUserProfile(String username) async {
    try {
      final response = await _dioClient.dio.get('users/$username');
      if (response.statusCode == 200) {
        return GithubUser.fromJson(response.data);
      } else {
        throw Exception("User not found");
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<List<GithubRepoModel>> getUserRepos(String username) async {
    try {
      final response = await _dioClient.dio.get('users/$username/repos?per_page=100');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => GithubRepoModel.fromJson(json)).toList();
      } else {
        throw Exception("Repositories not found");
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getRepoDetail(String owner, String repo) async {
    try {
      final response = await _dioClient.dio.get('repos/$owner/$repo');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<String> getRepoReadme(String owner, String repo) async {
    try {
      final response = await _dioClient.dio.get(
        'repos/$owner/$repo/readme',
        options: Options(headers: {'Accept': 'application/vnd.github.v3.raw'}),
      );
      return response.data.toString();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return "No README available.";
      }
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response != null) {
      return Exception("Server Error: ${e.response?.data['message'] ?? 'Something went wrong'}");
    } else {
      return Exception("Check Your Network Connection");
    }
  }
}