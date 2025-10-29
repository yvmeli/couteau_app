import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/gender_screen.dart';
import 'screens/age_screen.dart';
import 'screens/universities_screen.dart';
import 'screens/weather_rd_screen.dart';
import 'screens/pokemon_screen.dart';
import 'screens/wordpress_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const CouteauApp());
}

class CouteauApp extends StatelessWidget {
  const CouteauApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorSchemeSeed: Colors.indigo,
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'Couteau App',
      theme: theme,
      routes: {
        '/': (_) => const _Shell(child: HomeScreen(), title: "Inicio"),
        '/gender': (_) => const _Shell(child: GenderScreen(), title: "Predicción de Género"),
        '/age': (_) => const _Shell(child: AgeScreen(), title: "Predicción de Edad"),
        '/universities': (_) => const _Shell(child: UniversitiesScreen(), title: "Universidades por País"),
        '/weather': (_) => const _Shell(child: WeatherRDScreen(), title: "Clima RD"),
        '/pokemon': (_) => const _Shell(child: PokemonScreen(), title: "Pokémon"),
        '/wp': (_) => const _Shell(child: WordPressScreen(), title: "Noticias WordPress"),
        '/about': (_) => const _Shell(child: AboutScreen(), title: "Acerca de"),
      },
      initialRoute: '/',
    );
  }
}

class _Shell extends StatelessWidget {
  final Widget child;
  final String title;
  const _Shell({required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: _Fab(),
      bottomNavigationBar: _BottomBar(currentTitle: title),
    );
  }
}

class _Fab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {}, 
      child: PopupMenuButton<String>(
        tooltip: "Ir a...",
        itemBuilder: (ctx) => const [
          PopupMenuItem(value: '/', child: Text("Inicio")),
          PopupMenuItem(value: '/gender', child: Text("Género")),
          PopupMenuItem(value: '/age', child: Text("Edad")),
          PopupMenuItem(value: '/universities', child: Text("Universidades")),
          PopupMenuItem(value: '/weather', child: Text("Clima RD")),
          PopupMenuItem(value: '/pokemon', child: Text("Pokémon")),
          PopupMenuItem(value: '/wp', child: Text("WordPress")),
          PopupMenuItem(value: '/about', child: Text("Acerca de")),
        ],
        onSelected: (route) => Navigator.of(context).pushReplacementNamed(route),
        child: const Icon(Icons.apps), 
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final String currentTitle;
  const _BottomBar({required this.currentTitle});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _indexForTitle(currentTitle),
      onDestinationSelected: (i) => Navigator.of(context).pushReplacementNamed(_routeForIndex(i)),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: "Inicio"),
        NavigationDestination(icon: Icon(Icons.male), label: "Género"),
        NavigationDestination(icon: Icon(Icons.cake), label: "Edad"),
        NavigationDestination(icon: Icon(Icons.school), label: "Univ."),
        NavigationDestination(icon: Icon(Icons.cloud), label: "Clima"),
        NavigationDestination(icon: Icon(Icons.catching_pokemon), label: "Pokémon"),
        NavigationDestination(icon: Icon(Icons.web), label: "WP"),
        NavigationDestination(icon: Icon(Icons.info), label: "Acerca"),
      ],
    );
  }

  int _indexForTitle(String t) {
    switch (t) {
      case "Inicio": return 0;
      case "Predicción de Género": return 1;
      case "Predicción de Edad": return 2;
      case "Universidades por País": return 3;
      case "Clima RD": return 4;
      case "Pokémon": return 5;
      case "Noticias WordPress": return 6;
      case "Acerca de": return 7;
    }
    return 0;
    }

  String _routeForIndex(int i) {
    switch (i) {
      case 0: return '/';
      case 1: return '/gender';
      case 2: return '/age';
      case 3: return '/universities';
      case 4: return '/weather';
      case 5: return '/pokemon';
      case 6: return '/wp';
      case 7: return '/about';
      default: return '/';
    }
  }
}
