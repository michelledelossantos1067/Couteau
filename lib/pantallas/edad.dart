import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PantallaEdad extends StatefulWidget {
  const PantallaEdad({super.key});

  @override
  State<PantallaEdad> createState() => _PantallaEdadState();
}

class _PantallaEdadState extends State<PantallaEdad> {
  final _controladorNombre = TextEditingController();
  int? _edad;
  bool _cargando = false;
  String? _error;

  String get _categoria {
    if (_edad == null) return '';
    if (_edad! < 30) return 'Joven';
    if (_edad! < 60) return 'Adulto';
    return 'Anciano';
  }

  String get _emoji {
    if (_edad == null) return '';
    if (_edad! < 30) return '🧑';
    if (_edad! < 60) return '👨';
    return '🧓';
  }

  Color get _colorCategoria {
    if (_edad == null) return Colors.grey;
    if (_edad! < 30) return Colors.green;
    if (_edad! < 60) return Colors.orange;
    return Colors.blueGrey;
  }

  String get _urlImagen {
    if (_edad == null) return '';
    if (_edad! < 30) {
      return 'https://cdn-icons-png.flaticon.com/512/1570/1570085.png';
    }
    if (_edad! < 60) {
      return 'https://cdn-icons-png.flaticon.com/512/1570/1570096.png';
    }
    return 'https://cdn-icons-png.flaticon.com/512/1570/1570088.png';
  }

  Future<void> _predecirEdad() async {
    final nombre = _controladorNombre.text.trim();
    if (nombre.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _edad = null;
    });

    try {
      final respuesta = await http.get(
        Uri.parse('https://api.agify.io/?name=${Uri.encodeComponent(nombre)}'),
      );
      final datos = json.decode(respuesta.body);
      setState(() {
        _edad = datos['age'] as int?;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al conectar con el servidor';
        _cargando = false;
      });
    }
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.cake, size: 70, color: Color.fromARGB(235, 170, 0, 255)),
          const SizedBox(height: 16),
          const Text(
            'Predice la edad de una persona por su nombre',
            style: TextStyle(fontSize: 15, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controladorNombre,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              hintText: 'ej: Juan, Ana...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            onSubmitted: (_) => _predecirEdad(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _cargando ? null : _predecirEdad,
              icon: _cargando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
              label: const Text('Predecir Edad'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 115, 255),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          const SizedBox(height: 24),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          if (_edad != null) ...[
            Image.network(
              _urlImagen,
              width: 130,
              height: 130,
              errorBuilder: (c, e, s) =>
                  Text(_emoji, style: const TextStyle(fontSize: 90)),
            ),
            const SizedBox(height: 12),
            Text(
              '${_edad!} años',
              style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              decoration: BoxDecoration(
                color: _colorCategoria,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '$_emoji $_categoria',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _edad! < 30
                      ? 'Con menos de 30 años eres considerado joven. ¡La vida está llena de posibilidades!'
                      : _edad! < 60
                          ? 'Entre 30 y 59 años eres un adulto en plena madurez. ¡Etapa de logros y experiencia!'
                          : 'A partir de los 60 años eres un anciano lleno de sabiduría y experiencia de vida.',
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}