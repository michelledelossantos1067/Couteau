import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class PantallaPokemon extends StatefulWidget {
  const PantallaPokemon({super.key});

  @override
  State<PantallaPokemon> createState() => _PantallaPokemonState();
}

class _PantallaPokemonState extends State<PantallaPokemon> {
  final _controladorNombre = TextEditingController();
  Map<String, dynamic>? _pokemon;
  bool _cargando = false;
  String? _error;
  final _reproductor = AudioPlayer();
  bool _reproduciendo = false;

  Future<void> _buscarPokemon() async {
    final nombre = _controladorNombre.text.trim().toLowerCase();
    if (nombre.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _pokemon = null;
    });

    try {
      final respuesta = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon/$nombre'),
      );
      if (respuesta.statusCode == 200) {
        setState(() {
          _pokemon = json.decode(respuesta.body);
          _cargando = false;
        });
      } else {
        setState(() {
          _error = 'Pokémon "$nombre" no encontrado';
          _cargando = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al buscar el Pokémon';
        _cargando = false;
      });
    }
  }

  Future<void> _reproducirSonido() async {
    if (_pokemon == null) return;
    final cries = _pokemon!['cries'] as Map<String, dynamic>?;
    final urlSonido = cries?['latest'] as String?;
    if (urlSonido == null) return;

    setState(() => _reproduciendo = true);
    try {
      await _reproductor.stop();
      await _reproductor.play(UrlSource(urlSonido));
      _reproductor.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _reproduciendo = false);
      });
    } catch (e) {
      setState(() => _reproduciendo = false);
    }
  }

  List<String> _obtenerTipos() {
    final tipos = _pokemon!['types'] as List;
    return tipos.map((t) => t['type']['name'].toString()).toList();
  }

  Color _colorTipo(String tipo) {
    const colores = {
      'fire': Colors.orange,
      'water': Colors.blue,
      'grass': Colors.green,
      'electric': Colors.yellow,
      'psychic': Colors.pink,
      'ice': Colors.cyan,
      'dragon': Colors.indigo,
      'dark': Colors.brown,
      'fairy': Colors.pinkAccent,
      'normal': Colors.grey,
      'fighting': Colors.red,
      'flying': Colors.lightBlue,
      'poison': Colors.purple,
      'ground': Colors.amber,
      'rock': Colors.brown,
      'bug': Colors.lightGreen,
      'ghost': Colors.deepPurple,
      'steel': Colors.blueGrey,
    };
    return colores[tipo] ?? Colors.grey;
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _reproductor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.catching_pokemon, size: 50, color: Colors.red),
          const SizedBox(height: 8),
          TextField(
            controller: _controladorNombre,
            decoration: const InputDecoration(
              labelText: 'Nombre del Pokémon',
              hintText: 'ej: pikachu, charizard, mewtwo...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.catching_pokemon),
            ),
            onSubmitted: (_) => _buscarPokemon(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _cargando ? null : _buscarPokemon,
              icon: _cargando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
              label: const Text('Buscar Pokémon'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center),
            ),
          if (_pokemon != null)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    Text(
                      _pokemon!['name'].toString().toUpperCase(),
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _obtenerTipos()
                          .map((tipo) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _colorTipo(tipo),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tipo.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Image.network(
                        _pokemon!['sprites']['other']['official-artwork']
                                ['front_default'] ??
                            '',
                        height: 200,
                        errorBuilder: (c, e, s) => const Icon(
                            Icons.catching_pokemon,
                            size: 120,
                            color: Colors.red),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.bolt,
                                    color: Color.fromARGB(255, 0, 255, 157), size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  'Experiencia base: ${_pokemon!['base_experience']}',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Divider(),
                            const Text('Habilidades:',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: (_pokemon!['abilities'] as List)
                                  .map((a) => Chip(
                                        label: Text(
                                            a['ability']['name'].toString()),
                                        backgroundColor:
                                            Colors.orange.shade50,
                                        side: BorderSide(
                                            color: const Color.fromARGB(255, 255, 128, 187)),
                                        avatar: a['is_hidden'] == true
                                            ? const Icon(Icons.visibility_off,
                                                size: 14)
                                            : null,
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _reproduciendo ? null : _reproducirSonido,
                        icon: Icon(_reproduciendo
                            ? Icons.volume_up
                            : Icons.play_circle_fill),
                        label: Text(_reproduciendo
                            ? 'Reproduciendo...'
                            : 'Escuchar Sonido'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 45, 213, 251),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}