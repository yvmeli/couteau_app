import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> {
  final _controller = TextEditingController();
  int? age;
  String? stage;
  bool loading = false;
  String? error;

  String _stageFor(int a) {
    if (a < 30) return "joven";
    if (a < 60) return "adulto";
    return "anciano";
  }

  String _assetForStage(String s) {
    switch (s) {
      case "joven": return "assets/young.png";
      case "adulto": return "assets/adult.png";
      default: return "assets/elderly.png";
    }
  }

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() { loading = true; error = null; });
    try {
      final url = Uri.parse("https://api.agify.io/?name=$name");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final a = data["age"];
        if (a is int) {
          final s = _stageFor(a);
          setState(() { age = a; stage = s; });
        } else {
          setState(() { error = "Respuesta inesperada"; });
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

  @override
  Widget build(BuildContext context) {
    final img = stage == null ? null : _assetForStage(stage!);

    return Scaffold(
      appBar: AppBar(title: const Text("Predicción de Edad")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Nombre",
                hintText: "Ej: meelad, yameli",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : _predict,
              child: const Text("Predecir"),
            ),
            const SizedBox(height: 16),
            if (loading) const CircularProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
            if (age != null && stage != null)
              Column(
                children: [
                  Text("Edad estimada: $age", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Clasificación: ${stage![0].toUpperCase()}${stage!.substring(1)}"),
                  const SizedBox(height: 12),
                  if (img != null) Image.asset(img, height: 140),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
