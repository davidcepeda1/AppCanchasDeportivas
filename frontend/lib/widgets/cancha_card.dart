import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cancha.dart';

class CanchaCard extends StatelessWidget {
  final Cancha cancha;
  final VoidCallback onTap;

  const CanchaCard({super.key, required this.cancha, required this.onTap});

  Color _colorForTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'fútbol':
      case 'futbol':
        return const Color(0xFF2E7D32);
      case 'tenis':
        return const Color(0xFFF9A825);
      case 'básquet':
      case 'basquet':
      case 'basketball':
        return const Color(0xFFE65100);
      case 'voleibol':
      case 'vóley':
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFF6A1B9A);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoColor = _colorForTipo(cancha.tipo);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: cancha.estaDisponible ? onTap : null,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _buildImage(),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cancha.nombre,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: tipoColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: tipoColor.withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                cancha.tipo,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: tipoColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'S/. ${cancha.precioPorHora.toStringAsFixed(0)}/hr',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (!cancha.estaDisponible)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.55),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange[800],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Mantenimiento',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (cancha.imagenUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: cancha.imagenUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorWidget: (ctx, url, err) => _gradientPlaceholder(),
        placeholder: (ctx, url) => _gradientPlaceholder(),
      );
    }
    return _gradientPlaceholder();
  }

  Widget _gradientPlaceholder() {
    final color = _colorForTipo(cancha.tipo);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.6)],
        ),
      ),
      child: Center(
        child: Icon(Icons.sports_soccer, size: 48, color: Colors.white.withValues(alpha: 0.7)),
      ),
    );
  }
}
