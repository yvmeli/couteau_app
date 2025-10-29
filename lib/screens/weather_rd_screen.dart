import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherRDScreen extends StatefulWidget {
  const WeatherRDScreen({super.key});

  @override
  State<WeatherRDScreen> createState() => _WeatherRDScreenState();
}

class _WeatherRDScreenState extends State<WeatherRDScreen> {
  bool loading = false;
  String? error;
  double? temp;
  double? precip;
  int? code;

  
  Future<void> _fetch() async {
    setState(() { loading = true; error = null; });
    try {
      final url = Uri.parse(
        "https://api.open-meteo.com/v1/forecast?latitude=18.7357&longitude=-70.1627&current=temperature_2m,precipitation,weather_code"
      );
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final current = data["current"];
        setState(() {
          temp = (current?["temperature_2m"] as num?)?.toDouble();
          precip = (current?["precipitation"] as num?)?.toDouble();
          code = current?["weather_code"];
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

  String _describeCode(int? c) {
    if (c == null) return "-";
    
    if (c == 0) return "Despejado";
    if ([1,2,3].contains(c)) return "Parcial nublado";
    if ([45,48].contains(c)) return "Niebla";
    if ([51,53,55,56,57].contains(c)) return "Llovizna";
    if ([61,63,65,66,67,80,81,82].contains(c)) return "Lluvia";
    if ([71,73,75,77,85,86].contains(c)) return "Nieve";
    if ([95,96,99].contains(c)) return "Tormenta";
    return "Clima variable";
  }

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final desc = _describeCode(code);

    return Scaffold(
      appBar: AppBar(title: const Text("Clima en RD (hoy)")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (loading) const LinearProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: Text("Temperatura: ${temp?.toStringAsFixed(1) ?? '-'} °C"),
                subtitle: Text("Precipitación: ${precip?.toStringAsFixed(2) ?? '-'} mm\n$desc"),
              ),
            ),
            const SizedBox(height: 8),
            const Text("Fuente: Open-Meteo (sin API key)"),
          ],
        ),
      ),
    );
  }
}
