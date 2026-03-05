import 'package:flutter/material.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                'https://upload.wikimedia.org/wikipedia/commons/thumb/0/06/Toolbox_on_Wheel.jpg/640px-Toolbox_on_Wheel.jpg',
                width: 280,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, st) => const Icon(
                  Icons.handyman,
                  size: 150,
                  color: Color.fromARGB(205, 5, 220, 138),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Caja de Herramientas',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(223, 5, 94, 54)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Bienvenido a tu aplicación multi-funcional.\nAbre el menú lateral para explorar todas las herramientas disponibles.',
              style: TextStyle(fontSize: 15, color: Color.fromARGB(255, 80, 79, 79)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: const [
                _TarjetaHerramienta(icono: Icons.person, texto: 'Género'),
                _TarjetaHerramienta(icono: Icons.cake, texto: 'Edad'),
                _TarjetaHerramienta(icono: Icons.school, texto: 'Universidades'),
                _TarjetaHerramienta(icono: Icons.wb_sunny, texto: 'Clima'),
                _TarjetaHerramienta(icono: Icons.catching_pokemon, texto: 'Pokémon'),
                _TarjetaHerramienta(icono: Icons.article, texto: 'Noticias'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaHerramienta extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _TarjetaHerramienta({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: const Color.fromARGB(190, 127, 215, 190)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icono, color: const Color.fromARGB(224, 106, 180, 167), size: 28),
          const SizedBox(height: 4),
          Text(texto,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}