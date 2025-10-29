import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final _controller = TextEditingController(text: "pikachu");
  bool loading = false;
  String? error;
  Map<String, dynamic>? data;
  final _player = AudioPlayer();

  Future<void> _fetch() async {
    final name = _controller.text.trim().toLowerCase();
    if (name.isEmpty) return;
    setState(() { loading = true; error = null; data = null; });
    try {
      final url = Uri.parse("https://pokeapi.co/api/v2/pokemon/$name");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        setState(() { data = d; });
      } else {
        error = "No encontrado (${res.statusCode})";
      }
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() { loading = false; });
    }
  }

  Future<void> _playCry() async {
    final cry = data?["cries"]?["latest"];
    if (cry is String) {
      await _player.stop();
      await _player.play(UrlSource(cry));
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sprites = data?["sprites"];
    final imageUrl = sprites?["other"]?["official-artwork"]?["front_default"] ?? sprites?["front_default"];
    final baseExp = data?["base_experience"];
    final abilities = (data?["abilities"] as List?)?.map((e) => e["ability"]?["name"]).whereType<String>().toList() ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text("Pokémon")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Nombre del Pokémon",
                hintText: "Ej: pikachu, charizard...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: loading ? null : _fetch, child: const Text("Buscar")),
            const SizedBox(height: 12),
            if (loading) const LinearProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
            if (data != null)
              Expanded(
                child: ListView(
                  children: [
                    if (imageUrl != null) Center(child: Image.network(imageUrl, height: 160)),
                    const SizedBox(height: 8),
                    ListTile(
                      title: const Text("Experiencia base"),
                      subtitle: Text("${baseExp ?? '-'}"),
                    ),
                    ListTile(
                      title: const Text("Habilidades"),
                      subtitle: Text(abilities.isEmpty ? "-" : abilities.join(", ")),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _playCry,
                      icon: const Icon(Icons.volume_up),
                      label: const Text("Reproducir sonido (latest)"),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
