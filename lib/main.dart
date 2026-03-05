import 'package:flutter/material.dart';
import 'pantallas/inicio.dart';
import 'pantallas/genero.dart';
import 'pantallas/edad.dart';
import 'pantallas/universidades.dart';
import 'pantallas/clima.dart';
import 'pantallas/pokemon.dart';
import 'pantallas/noticias.dart';
import 'pantallas/acerca.dart';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caja de Herramientas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 0, 255, 221)),
        useMaterial3: true,
      ),
      home: const PantallaBase(),
    );
  }
}

class PantallaBase extends StatefulWidget {
  const PantallaBase({super.key});

  @override
  State<PantallaBase> createState() => _PantallaBaseState();
}

class _PantallaBaseState extends State<PantallaBase> {
  int _indiceActual = 0;

  final List<Widget> _pantallas = [
    const PantallaInicio(),
    const PantallaGenero(),
    const PantallaEdad(),
    const PantallaUniversidades(),
    const PantallaClima(),
    const PantallaPokemon(),
    const PantallaNoticias(),
    const PantallaAcerca(),
  ];

  final List<String> _titulos = [
    'Inicio',
    'Predictor de Género',
    'Predictor de Edad',
    'Universidades',
    'Clima en RD',
    'Pokémon',
    'Noticias WordPress',
    'Acerca de',
  ];

  final List<IconData> _iconos = [
    Icons.home,
    Icons.person,
    Icons.cake,
    Icons.school,
    Icons.wb_sunny,
    Icons.catching_pokemon,
    Icons.article,
    Icons.info,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indiceActual]),
        backgroundColor: const Color.fromARGB(255, 0, 157, 255),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color.fromARGB(255, 0, 106, 255)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.handyman, size: 50, color: Colors.white),
                  SizedBox(height: 8),
                  Text(
                    'Caja de Herramientas',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            for (int i = 0; i < _titulos.length; i++)
              ListTile(
                leading: Icon(
                  _iconos[i],
                  color: _indiceActual == i ? const Color.fromARGB(255, 0, 174, 255) : Colors.grey,
                ),
                title: Text(_titulos[i]),
                selected: _indiceActual == i,
                selectedTileColor: const Color.fromARGB(169, 111, 0, 255).withOpacity(0.1),
                onTap: () {
                  setState(() => _indiceActual = i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: _pantallas[_indiceActual],
    );
  }
}