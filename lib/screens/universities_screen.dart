import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  final _controller = TextEditingController(text: "Dominican Republic");
  bool loading = false;
  String? error;
  List<dynamic> items = [];

  Future<void> _fetch() async {
    final country = _controller.text.trim();
    if (country.isEmpty) return;
    setState(() { loading = true; error = null; items = []; });
    try {
      final url = Uri.parse("https://adamix.net/proxy.php?country=${Uri.encodeQueryComponent(country)}");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is List) {
          setState(() { items = data; });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Universidades por País")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Nombre del país (en inglés)",
                hintText: "Ej: Dominican Republic",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: loading ? null : _fetch, child: const Text("Buscar")),
            const SizedBox(height: 12),
            if (loading) const LinearProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final u = items[i];
                  final name = u["name"] ?? "";
                  final domains = (u["domains"] as List?)?.join(", ");
                  final webPages = (u["web_pages"] as List?) ?? [];
                  final firstLink = webPages.isNotEmpty ? webPages.first : null;

                  return Card(
                    child: ListTile(
                      title: Text(name),
                      subtitle: Text("Dominio(s): ${domains ?? '-'}"),
                      trailing: firstLink != null
                          ? IconButton(
                              icon: const Icon(Icons.open_in_new),
                              onPressed: () => _open(firstLink),
                            )
                          : null,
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
