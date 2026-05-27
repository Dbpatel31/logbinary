class GithubRepoModel {
  final String name;
  final String? description;
  final int stargazersCount;
  final int forksCount;
  final String? language;
  final DateTime? updatedAt;

  GithubRepoModel({
    required this.name,
    this.description,
    required this.stargazersCount,
    required this.forksCount,
    this.language,
    this.updatedAt,
  });


  factory GithubRepoModel.fromJson(Map<String, dynamic> json) {
    return GithubRepoModel(
      name: json['name'] ?? '',
      description: json['description'],
      stargazersCount: json['stargazers_count'] ?? 0,
      forksCount: json['forks_count'] ?? 0,
      language: json['language'],
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'stargazers_count': stargazersCount,
      'forks_count': forksCount,
      'language': language,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}