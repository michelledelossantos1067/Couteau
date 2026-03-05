import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PantallaGenero extends StatefulWidget {
  const PantallaGenero({super.key});

  @override
  State<PantallaGenero> createState() => _PantallaGeneroState();
}

class _PantallaGeneroState extends State<PantallaGenero> {
  final _controladorNombre = TextEditingController();
  String? _genero;
  double? _probabilidad;
  bool _cargando = false;
  String? _error;

  Future<void> _predecirGenero() async {
    final nombre = _controladorNombre.text.trim();
    if (nombre.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _genero = null;
    });

    try {
      final respuesta = await http.get(
        Uri.parse('https://api.genderize.io/?name=${Uri.encodeComponent(nombre)}'),
      );
      final datos = json.decode(respuesta.body);
      setState(() {
        _genero = datos['gender'];
        _probabilidad = (datos['probability'] as num?)?.toDouble();
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al conectar con el servidor';
        _cargando = false;
      });
    }
  }

  Color get _colorFondo {
    if (_genero == 'male') return Colors.blue.shade100;
    if (_genero == 'female') return Colors.pink.shade100;
    return Colors.grey.shade50;
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      color: _colorFondo,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_search, size: 70, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'Ingresa un nombre y te digo si es hombre o mujer',
              style: TextStyle(fontSize: 15, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controladorNombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'ej: Dianny, Elian etc...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
                filled: true,
                fillColor: Colors.white,
              ),
              onSubmitted: (_) => _predecirGenero(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _cargando ? null : _predecirGenero,
                icon: _cargando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.search),
                label: const Text('Predecir Género'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 145, 255),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_genero != null) ...[
              Icon(
                _genero == 'male' ? Icons.male : Icons.female,
                size: 90,
                color: _genero == 'male' ? Colors.blue : Colors.pink,
              ),
              const SizedBox(height: 8),
              Text(
                _genero == 'male' ? 'Masculino' : 'Femenino',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: _genero == 'male' ? Colors.blue : Colors.pink,
                ),
              ),
              if (_probabilidad != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Probabilidad: ${(_probabilidad! * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _probabilidad,
                    minHeight: 14,
                    backgroundColor: Colors.white,
                    color: _genero == 'male' ? Colors.blue : Colors.pink,
                  ),
                ),
              ],
            ] else if (!_cargando)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '¿Masculino o Femenino?\nEscribe un nombre para descubrirlo',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.black45),
                ),
              ),
          ],
        ),
      ),
    );
  }
}