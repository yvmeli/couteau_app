import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  final _controller = TextEditingController();
  String? gender;
  double? probability;
  bool loading = false;
  String? error;

  Future<void> _predict() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() { loading = true; error = null; });
    try {
      final url = Uri.parse("https://api.genderize.io/?name=$name");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          gender = data["gender"];
          probability = (data["probability"] as num?)?.toDouble();
        });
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
    final isMale = gender == "male";
    final bg = gender == null
        ? Colors.transparent
        : (isMale ? Colors.blue.withOpacity(0.15) : Colors.pink.withOpacity(0.15));

    return Scaffold(
      appBar: AppBar(title: const Text("Predicción de Género")),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        color: bg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: "Nombre",
                  hintText: "Ej: irma, miguel, alex",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: loading ? null : _predict,
                icon: const Icon(Icons.search),
                label: const Text("Predecir"),
              ),
              const SizedBox(height: 16),
              if (loading) const CircularProgressIndicator(),
              if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
              if (gender != null) Card(
                child: ListTile(
                  title: Text("Género: ${gender!}"),
                  subtitle: Text("Probabilidad: ${(probability ?? 0)*100 ~/ 1}%"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 