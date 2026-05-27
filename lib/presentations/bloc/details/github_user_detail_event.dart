abstract class GithubUserDetailEvent {}

class LoadUserProfile extends GithubUserDetailEvent {
  final String username;
  LoadUserProfile(this.username);
}

class ChangeRepoSort extends GithubUserDetailEvent {
  final String sortBy; // 'Stars' | 'Forks' | 'Updated'
  ChangeRepoSort(this.sortBy);
}