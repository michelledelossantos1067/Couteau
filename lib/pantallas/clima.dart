import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PantallaClima extends StatefulWidget {
  const PantallaClima({super.key});

  @override
  State<PantallaClima> createState() => _PantallaClimaState();
}

class _PantallaClimaState extends State<PantallaClima> {
  Map<String, dynamic>? _datos;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarClima();
  }

  Future<void> _cargarClima() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final respuesta = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=18.4861&longitude=-69.9312'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
        'precipitation,weather_code,wind_speed_10m,cloud_cover'
        '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,sunrise,sunset'
        '&timezone=America%2FSanto_Domingo&forecast_days=1',
      ));
      setState(() {
        _datos = json.decode(respuesta.body);
        _cargando = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar el clima';
        _cargando = false;
      });
    }
  }

  String _descripcionClima(int codigo) {
    if (codigo == 0) return 'Cielo despejado ';
    if (codigo <= 2) return 'Parcialmente nublado ';
    if (codigo == 3) return 'Nublado ';
    if (codigo <= 48) return 'Niebla ';
    if (codigo <= 57) return 'Llovizna ';
    if (codigo <= 67) return 'Lluvia ';
    if (codigo <= 77) return 'Nevada ';
    if (codigo <= 82) return 'Aguacero ';
    return 'Tormenta eléctrica ';
  }

  IconData _iconoClima(int codigo) {
    if (codigo == 0) return Icons.wb_sunny;
    if (codigo <= 3) return Icons.cloud;
    if (codigo <= 48) return Icons.foggy;
    if (codigo <= 82) return Icons.umbrella;
    return Icons.thunderstorm;
  }

  Color _colorClima(int codigo) {
    if (codigo == 0) return Colors.orange;
    if (codigo <= 3) return Colors.blueGrey;
    if (codigo <= 48) return Colors.grey;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color.fromARGB(255, 3, 171, 217)),
            SizedBox(height: 16),
            Text('Cargando clima...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 12),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _cargarClima,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final actual = _datos!['current'] as Map<String, dynamic>;
    final diario = _datos!['daily'] as Map<String, dynamic>;
    final codigo = actual['weather_code'] as int;
    final temperatura = actual['temperature_2m'];
    final sensacion = actual['apparent_temperature'];
    final humedad = actual['relative_humidity_2m'];
    final viento = actual['wind_speed_10m'];
    final precipitacion = actual['precipitation'];
    final nubes = actual['cloud_cover'];
    final tempMax = (diario['temperature_2m_max'] as List)[0];
    final tempMin = (diario['temperature_2m_min'] as List)[0];
    final precipDia = (diario['precipitation_sum'] as List)[0];
    final amanecer = (diario['sunrise'] as List)[0].toString().split('T').last;
    final atardecer = (diario['sunset'] as List)[0].toString().split('T').last;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            '🇩🇴 Santo Domingo',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            'República Dominicana',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _colorClima(codigo).withOpacity(0.8),
                  _colorClima(codigo).withOpacity(0.4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(_iconoClima(codigo), size: 80, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  '$temperatura°C',
                  style: const TextStyle(
                      fontSize: 58,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  _descripcionClima(codigo),
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sensación: $sensacion°C',
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _tarjetaMini('🌡️ Máx', '$tempMax°C', Colors.red.shade100),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tarjetaMini('🌡️ Mín', '$tempMin°C', Colors.blue.shade100),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _filaDato('Humedad', '$humedad%'),
                  _filaDato('Viento', '$viento km/h'),
                  _filaDato('Precipitación actual', '$precipitacion mm'),
                  _filaDato('Precipitación del día', '$precipDia mm'),
                  _filaDato('Nubosidad', '$nubes%'),
                  _filaDato('Amanecer', amanecer),
                  _filaDato('Atardecer', atardecer),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _cargarClima,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar'),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 136, 255), foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaMini(String etiqueta, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(etiqueta, style: const TextStyle(fontSize: 13)),
          Text(valor,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _filaDato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: const TextStyle(fontSize: 14)),
          Text(valor,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}