import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PantallaNoticias extends StatefulWidget {
  const PantallaNoticias({super.key});

  @override
  State<PantallaNoticias> createState() => _PantallaNoticiasState();
}

class _PantallaNoticiasState extends State<PantallaNoticias> {
  List<dynamic> _noticias = [];
  bool _cargando = true;
  String? _error;

  static const String _urlSitio = 'https://wptavern.com';
  static const String _urlApi =
      '$_urlSitio/wp-json/wp/v2/posts?per_page=3&_fields=id,title,excerpt,link,date,featured_media';

  @override
  void initState() {
    super.initState();
    _cargarNoticias();
  }

  Future<void> _cargarNoticias() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final respuesta = await http.get(Uri.parse(_urlApi));
      final datos = json.decode(respuesta.body);
      setState(() {
        _noticias = datos;
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar las noticias';
        _cargando = false;
      });
    }
  }

  String _limpiarHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&#8230;', '...')
        .replaceAll('&amp;', '&')
        .replaceAll('&#8217;', "'")
        .replaceAll('&#8220;', '"')
        .replaceAll('&#8221;', '"')
        .replaceAll('\n', ' ')
        .trim();
  }

  String _formatearFecha(String fecha) {
    try {
      final dt = DateTime.parse(fecha);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return fecha;
    }
  }

  Future<void> _abrirUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color.fromARGB(239, 89, 0, 255)),
            SizedBox(height: 16),
            Text('Cargando noticias...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Color.fromARGB(255, 244, 54, 89)),
            const SizedBox(height: 12),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _cargarNoticias,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _abrirUrl(_urlSitio),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueGrey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    '$_urlSitio/favicon.ico',
                    width: 32,
                    height: 32,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.web, size: 32, color: Colors.blue),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WP Tavern',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('wptavern.com',
                          style:
                              TextStyle(fontSize: 12, color: Colors.black45)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.article, color: Color.fromARGB(255, 0, 140, 255)),
              SizedBox(width: 6),
              Text('Últimas 3 noticias',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ..._noticias.map((noticia) {
            final titulo = _limpiarHtml(noticia['title']['rendered']);
            final resumen = _limpiarHtml(noticia['excerpt']['rendered']);
            final enlace = noticia['link'].toString();
            final fecha = _formatearFecha(noticia['date'].toString());

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$fecha',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black45),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      resumen,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () => _abrirUrl(enlace),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('Visitar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(230, 115, 0, 255),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          textStyle: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _cargarNoticias,
            icon: const Icon(Icons.refresh),
            label: const Text('Recargar noticias'),
          ),
        ],
      ),
    );
  }
}