import 'package:flutter/material.dart';
import '../../injection_container.dart';
import '../../domain/repositories/github_repository.dart';

class RepoDetailScreen extends StatelessWidget {
  final String username;
  final String repoName;

  const RepoDetailScreen({super.key, required this.username, required this.repoName});

  @override
  Widget build(BuildContext context) {
    final repo = sl<GithubRepository>();

    return Scaffold(
      appBar: AppBar(title: Text(repoName)),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([
          repo.getRepoDetail(username, repoName),
          repo.getRepoReadme(username, repoName),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final repoDetails = snapshot.data![0] as Map<String, dynamic>;
            final readmeContent = snapshot.data![1] as String;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repoDetails['full_name'] ?? repoName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(repoDetails['description'] ?? 'No description provided.', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoTile(Icons.star, "Stars", repoDetails['stargazers_count'].toString()),
                      _buildInfoTile(Icons.device_hub, "Forks", repoDetails['forks_count'].toString()),
                      _buildInfoTile(Icons.remove_red_eye, "Watchers", repoDetails['watchers_count'].toString()),
                    ],
                  ),
                  const Divider(height: 32),
                  const Text('README.md', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300)
                    ),
                    child: Text(readmeContent, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.black)),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('No details found.'));
        },
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String count) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey),
        const SizedBox(width: 4),
        Text('$title: ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(count),
      ],
    );
  }
}