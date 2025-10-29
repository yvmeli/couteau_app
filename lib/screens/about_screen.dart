import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    const name = "Yameli Martinez Taveras";
    const matricula = "2023-1390";
    const email = "20231390@itla.edu.do";
    const phone = "+1 849-453-1517";
    const githubUrl = "https://github.com/yvmeli";
    const linkedinUrl = "https://www.linkedin.com/in/yameli/";

    return Scaffold(
      appBar: AppBar(title: const Text("Acerca de")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundImage: AssetImage("assets/icon.png"), // tu foto
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text("Matrícula: $matricula"),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email),
                title: Text(email),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone),
                title: Text(phone),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _open(githubUrl),
                  icon: const Icon(Icons.code),
                  label: const Text("GitHub"),
                ),
                OutlinedButton.icon(
                  onPressed: () => _open(linkedinUrl),
                  icon: const Icon(Icons.person),
                  label: const Text("LinkedIn"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
