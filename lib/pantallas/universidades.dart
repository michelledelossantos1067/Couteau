import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PantallaUniversidades extends StatefulWidget {
  const PantallaUniversidades({super.key});

  @override
  State<PantallaUniversidades> createState() => _PantallaUniversidadesState();
}

class _PantallaUniversidadesState extends State<PantallaUniversidades> {
  final _controladorPais = TextEditingController();
  List<dynamic> _universidades = [];
  bool _cargando = false;
  String? _error;
  String _paisBuscado = '';

  Future<void> _buscarUniversidades() async {
    final pais = _controladorPais.text.trim();
    if (pais.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _universidades = [];
      _paisBuscado = pais;
    });

    try {
      final respuesta = await http.get(
        Uri.parse(
            'https://adamix.net/proxy.php?country=${Uri.encodeComponent(pais)}'),
      );
      final datos = json.decode(respuesta.body);
      if (datos is List) {
        setState(() {
          _universidades = datos;
          _cargando = false;
        });
      } else {
        setState(() {
          _error = 'No se encontraron universidades para "$pais"';
          _cargando = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error al buscar universidades';
        _cargando = false;
      });
    }
  }

  Future<void> _abrirUrl(String url) async {
    final enlace = url.startsWith('http') ? url : 'https://$url';
    final uri = Uri.parse(enlace);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _controladorPais.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.school, size: 50, color: Color.fromARGB(255, 0, 119, 255)),
          const SizedBox(height: 8),
          TextField(
            controller: _controladorPais,
            decoration: const InputDecoration(
              labelText: 'País (en inglés)',
              hintText: 'ej: Dominican Republic, Mexico, Spain...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.flag),
            ),
            onSubmitted: (_) => _buscarUniversidades(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _cargando ? null : _buscarUniversidades,
              icon: _cargando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
              label: const Text('Buscar Universidades'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 128, 255),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
          const SizedBox(height: 8),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(_error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center),
            ),
          if (_universidades.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                '${_universidades.length} universidades en "$_paisBuscado"',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _universidades.length,
              itemBuilder: (context, indice) {
                final uni = _universidades[indice];
                final dominios = uni['domains'] as List? ?? [];
                final paginas = uni['web_pages'] as List? ?? [];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.school,
                                color: Color.fromARGB(255, 0, 98, 255), size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                uni['name'] ?? 'Sin nombre',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        if (dominios.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Dominio: ${dominios[0]}',
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.black54)),
                        ],
                        if (paginas.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () => _abrirUrl(paginas[0].toString()),
                            child: Text(
                              '${paginas[0]}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}