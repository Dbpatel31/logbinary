
class GithubUser {
  final String login;
  final String avatarUrl;
  final String? name;
  final String? bio;
  final int? followers;
  final int? following;     // 💡 Nullable
  final int? publicRepos;   // 💡 Nullable

  GithubUser({
    required this.login,
    required this.avatarUrl,
    this.name,
    this.bio,
    this.followers,
    this.following,
    this.publicRepos,
  });

  factory GithubUser.fromJson(Map<String, dynamic> json) {
    return GithubUser(
      login: json['login'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      name: json['name'] as String?,
      bio: json['bio'] as String?,


      followers: json['followers'] as int?,
      following: json['following'] as int?,
      publicRepos: json['public_repos'] as int?,
    );
  }
}