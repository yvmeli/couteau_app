import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class WordPressScreen extends StatefulWidget {
  const WordPressScreen({super.key});

  @override
  State<WordPressScreen> createState() => _WordPressScreenState();
}

class _WordPressScreenState extends State<WordPressScreen> {
  final _controller = TextEditingController(text: "https://wordpress.org/news");
  bool loading = false;
  String? error;
  List<dynamic> posts = [];

  Future<void> _fetch() async {
    final base = _controller.text.trim().replaceAll(RegExp(r'/$'), '');
    if (base.isEmpty) return;
    setState(() { loading = true; error = null; posts = []; });
    try {
      final url = Uri.parse("$base/wp-json/wp/v2/posts?per_page=3&_fields=link,title,excerpt");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          setState(() { posts = data; });
        } else {
          error = "Formato inesperado";
        }
      } else {
        error = "Error: ${res.statusCode}";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() { loading = false; });
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  @override
  Widget build(BuildContext context) {
    final logo = const FlutterLogo(size: 56); 

    return Scaffold(
      appBar: AppBar(title: const Text("Noticias WordPress")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              logo,
              const SizedBox(width: 12),
              const Expanded(child: Text("Ingresa la URL base de un sitio en WordPress")),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "URL base",
                hintText: "https://midominio.com",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: loading ? null : _fetch, child: const Text("Cargar últimas 3 noticias")),
            const SizedBox(height: 12),
            if (loading) const LinearProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
            Expanded(
              child: ListView.builder(
                itemCount: posts.length,
                itemBuilder: (_, i) {
                  final p = posts[i];
                  final title = p["title"]?["rendered"] ?? "";
                  final excerpt = p["excerpt"]?["rendered"] ?? "";
                  final link = p["link"] ?? "";

                  return Card(
                    child: ListTile(
                      title: Text(_stripHtml(title)),
                      subtitle: Text(_stripHtml(excerpt), maxLines: 3, overflow: TextOverflow.ellipsis),
                      trailing: IconButton(
                        icon: const Icon(Icons.open_in_new),
                        onPressed: () => _open(link),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
